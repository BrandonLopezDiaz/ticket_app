# Exploración: Opción de compartir en el listado de tickets

## Resumen ejecutivo

Se investigó la viabilidad de agregar un botón de compartir en cada tarjeta del listado de tickets, posicionado al lado izquierdo, sin romper el flujo de eliminación, impresión, navegación al detalle ni los filtros existentes. El análisis confirma que la implementación es viable con bajo esfuerzo, aprovechando capacidades ya presentes en el proyecto y sin nuevas dependencias externas.

---

## Estado actual

### Pantalla principal (`home_screen.dart` — 1117 líneas)

- **Widget principal**: `HomeScreen` → `ConsumerStatefulWidget` con estado `_deleteMode` y `_selectedIds`.
- **Lista de tickets**: `SliverList.separated` dentro de `CustomScrollView`, cada ticket se renderiza con el widget privado `_TicketCard`.
- **Layout actual de _TicketCard** (modo normal):

```
┌──────────────────────────────────────────────┐
│ [Expanded: Folio | Total]                    │
│ [Nombre cliente]  [Fecha]                    │
│ [Primer ítem...]              [🖨️ Imprimir] │
└──────────────────────────────────────────────┘
```

- **Layout en modo eliminación**: el checkbox aparece a la izquierda y el botón de imprimir se oculta.

```dart
// Código relevante de _TicketCard.build(), líneas 926–1017
Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    if (deleteMode) ...[
      Checkbox(value: selected, ...),
      const SizedBox(width: 4),
    ],
    Expanded(child: Column(...)),  // contenido del ticket
    if (!deleteMode) ...[
      const SizedBox(width: 8),
      IconButton.filledTonal(      // botón de imprimir a la derecha
        onPressed: onPrint,
        icon: const Icon(Icons.print_outlined),
      ),
    ],
  ],
)
```

### Servicio de exportación PDF (`pdf_export_service.dart` — 87 líneas)

- **Ya existe** `PdfExportService.exportAllTickets()`: exporta todos los tickets a un archivo PDF con fuente Roboto Mono, formato A4.
- **Ya existe** `PdfExportService.exportAndShare()`: exporta todos los tickets y abre el diálogo de compartir del SO mediante `Printing.sharePdf()` (paquete `printing` v5.14.2).
- **Limitación**: ambos métodos exportan TODOS los tickets. No existe un método para exportar/compartir un ticket individual.
- **NO se usa actualmente**: `exportAndShare()` no se llama desde ninguna pantalla — es código muerto.

### Dependencias relevantes (`pubspec.yaml`)

| Paquete | Versión | Rol |
|---------|---------|-----|
| `printing` | ^5.14.2 | `Printing.sharePdf()` — comparte PDF vía share sheet nativo |
| `pdf` | ^3.11.2 | Generación de documentos PDF |
| `share_plus` | **NO instalado** | No es necesario — `printing` ya cubre el caso de uso |

### Formateador de tickets (`ticket_formatter.dart` — 192 líneas)

- `TicketFormatter.asReceiptLines(ticket, {width})` → `List<String>` con líneas de recibo formateadas para impresora térmica.
- Formato monospace, ancho de 32 o 42 caracteres.
- Ya es usado tanto por `PrinterService` (impresión térmica) como por `PdfExportService` (PDF).

### Pruebas existentes (`test/configurable_secret_business_phones_test.dart` — 535 líneas)

- Pruebas widget para `HomeScreen`, `SettingsScreen`, `TicketFormScreen`, `ReceiptPreviewCard`.
- Usan `_FakeTicketRepository` y `_FakeSettingsRepository` con ProviderScope overrides.
- Ya existe una prueba de narrow width (320dp) para el modo eliminación.

---

## Áreas afectadas

| Archivo | Por qué se afecta | Tipo de cambio |
|---------|------------------|----------------|
| `lib/presentation/screens/home_screen.dart` | Agregar botón de compartir en `_TicketCard` y callback `onShare` | MODIFICAR |
| `lib/services/pdf_export_service.dart` | Agregar método `exportSingleTicket(Ticket)` para PDF individual | MODIFICAR |
| `lib/application/providers.dart` | Exponer `PdfExportService` si no está ya accesible (ya existe `pdfExportServiceProvider`) | Sin cambio |
| `test/configurable_secret_business_phones_test.dart` | Agregar pruebas para el nuevo botón de compartir y flujo | MODIFICAR |
| `pubspec.yaml` | **No requiere cambios** — `printing` ya está instalado | Sin cambio |
| `android/app/src/main/AndroidManifest.xml` | **No requiere cambios** — compartir PDF no necesita permisos nuevos | Sin cambio |

---

## Enfoques evaluados

### Enfoque A: Compartir ticket individual como PDF (RECOMENDADO)

El botón de compartir genera un PDF para UN solo ticket usando el formateador existente y abre el diálogo de compartir nativo del sistema operativo mediante `Printing.sharePdf()`.

**Layout propuesto (modo normal)**:

```
┌──────────────────────────────────────────────────────────┐
│ [📤] [Expanded: Folio | Total]                           │
│      [Nombre cliente]  [Fecha]            [🖨️ Imprimir] │
│      [Primer ítem...]                                    │
└──────────────────────────────────────────────────────────┘
```

**Layout propuesto (modo eliminación)** — el botón de compartir se OCULTA:

```
┌──────────────────────────────────────────────────────────┐
│ [☐] [Expanded: Folio | Total]                           │
│      [Nombre cliente]  [Fecha]                           │
│      [Primer ítem...]                                    │
└──────────────────────────────────────────────────────────┘
```

**Implementación**:

```dart
// Cambio en _TicketCard.build() — nuevo else antes del Expanded
Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    if (deleteMode) ...[
      Checkbox(value: selected, ...),
      const SizedBox(width: 4),
    ] else ...[
      // NUEVO: botón de compartir a la izquierda
      IconButton(
        onPressed: onShare,
        icon: const Icon(Icons.share_outlined, size: 20),
        tooltip: 'Compartir ticket',
        visualDensity: VisualDensity.compact,
      ),
      const SizedBox(width: 4),
    ],
    Expanded(child: Column(...)),
    if (!deleteMode) ...[
      const SizedBox(width: 8),
      IconButton.filledTonal(
        onPressed: onPrint,
        icon: const Icon(Icons.print_outlined),
        tooltip: 'Reimprimir',
      ),
    ],
  ],
)
```

**Flujo de compartir**:
1. Usuario toca 📤 en una tarjeta de ticket
2. `_shareTicket(ticket)` genera PDF de UN ticket con `PdfExportService.exportSingleTicket()`
3. `Printing.sharePdf(bytes: pdfBytes, filename: 'ticket_${ticket.folio}.pdf')`
4. El SO muestra el share sheet nativo (WhatsApp, Gmail, Bluetooth, etc.)

**Ventajas**:
- ✅ Sin nuevas dependencias — `printing` ^5.14.2 ya maneja `Printing.sharePdf()`
- ✅ PDF es un formato profesional y universalmente aceptado
- ✅ Sin permisos adicionales en AndroidManifest
- ✅ Mínimo código nuevo (~30 líneas en PdfExportService + ~20 líneas en home_screen)
- ✅ El usuario ya especificó "izquierda" como ubicación, y este diseño lo respeta

**Desventajas**:
- ❌ Requiere generación de PDF en caliente (1–2 segundos, aceptable para un solo ticket)
- ❌ Dos botones de acción (compartir + imprimir) en pantallas muy angostas (320dp) pueden sentirse apretados

**Esfuerzo**: Bajo (~50 líneas netas de código nuevo)

---

### Enfoque B: Compartir ticket individual como texto

Usar `Share.share()` del paquete `share_plus` para compartir el texto del ticket como string plano.

**Ventajas**:
- ✅ Más rápido (sin generación de PDF)
- ✅ Menor payload de datos

**Desventajas**:
- ❌ Requiere instalar `share_plus` como nueva dependencia (~1.5 MB extra en APK)
- ❌ El texto monospace del recibo se desalinea en apps de mensajería (fuente proporcional)
- ❌ Menos profesional — el PDF es más apropiado para tickets/documentos fiscales
- ❌ Si el usuario quiere el PDF después, habría que implementar ambos flujos

**Esfuerzo**: Medio (nueva dependencia + integración + decisión de formato)

---

### Enfoque C: Compartir como texto + PDF (selector de formato)

Ofrecer ambas opciones al usuario vía un diálogo o menú contextual.

**Ventajas**:
- ✅ Máxima flexibilidad para el usuario

**Desventajas**:
- ❌ Sobrecarga de UI — demasiadas opciones para una acción secundaria
- ❌ Requiere `share_plus` + lógica de PDF
- ❌ Complejidad innecesaria — el ticket no tiene requisitos de accesibilidad que exijan texto plano

**Esfuerzo**: Alto

---

## Recomendación

**Enfoque A — Compartir ticket individual como PDF**, con las siguientes decisiones de diseño:

1. **Botón izquierdo**: `IconButton` con `Icons.share_outlined`, tamaño 20, `visualDensity: VisualDensity.compact` (~40dp touch target con padding interno de Material 3).
2. **Ocultar en modo eliminación**: mismo comportamiento que el botón de imprimir — solo se muestra en modo normal.
3. **Sin cambios en `_TicketCard` constructor**: agregar un nuevo parámetro `onShare` (`VoidCallback`).
4. **Nuevo método `PdfExportService.exportSingleTicket(Ticket)`**: genera PDF de UN ticket (reusa `_ticketBlock` existente).
5. **SnackBar de feedback**: mostrar confirmación después de compartir exitosamente.

---

## Riesgos

| Riesgo | Severidad | Mitigación |
|--------|-----------|------------|
| **Pantallas angostas (320dp)**: dos botones de acción (compartir + imprimir) más el contenido del ticket pueden desbordarse | Media | Usar `Flexible`/`Expanded` en el texto del total, `maxLines: 1` + `overflow: TextOverflow.ellipsis`. El contenido ya tiene esto hoy. Probar en 320dp. |
| **Conflicto visual en modo eliminación**: el checkbox aparece donde estaría el botón de compartir | Baja | El botón de compartir se oculta en modo eliminación, igual que el de imprimir. El checkbox ocupa su lugar naturalmente. |
| **Rendimiento de generación PDF**: generar PDF en el momento del tap puede causar un micro-lag | Baja | Un ticket individual produce un PDF de ~1 página A4. La generación es < 500ms inclusive en dispositivos antiguos. Usar `showDialog` con `CircularProgressIndicator` si es necesario. |
| **Limpieza de archivos temporales**: `Printing.sharePdf()` crea un archivo temporal | Baja | `Printing.sharePdf()` del paquete `printing` maneja la creación y limpieza del archivo temporal automáticamente. |
| **Sin conexión a internet**: el share sheet funciona offline para apps locales (Bluetooth, archivos, etc.) | Baja | Funciona correctamente — no se requiere red. |

---

## Pruebas necesarias

1. **Widget test**: verificar que el ícono de compartir (`Icons.share_outlined`) se renderiza en cada tarjeta en modo normal.
2. **Widget test**: verificar que el ícono de compartir NO se renderiza en modo eliminación.
3. **Widget test**: verificar que el botón de compartir aparece a la izquierda (primer hijo del `Row` en modo normal).
4. **Widget test**: verificar que al tocar compartir se llama al callback `onShare`.
5. **Widget test**: verificar layout en pantalla angosta (320dp) con compartir + imprimir visibles.
6. **Unit test**: `PdfExportService.exportSingleTicket(ticket)` genera bytes PDF no vacíos.
7. **Unit test**: el PDF de un solo ticket contiene el folio esperado en el contenido.

---

## Listo para propuesta

**Sí**. La exploración confirma que la implementación es viable, acotada, y no introduce riesgos de arquitectura ni nuevas dependencias. Se recomienda proceder a la fase de propuesta (`sdd-propose`) con el Enfoque A como base.

---

## Referencias de código relevantes

| Ubicación | Líneas | Descripción |
|-----------|--------|-------------|
| `lib/presentation/screens/home_screen.dart:926-1017` | `_TicketCard.build()` | Layout actual de tarjeta — aquí se inserta el botón de compartir |
| `lib/services/pdf_export_service.dart:53-61` | `exportAndShare()` | Ya existe share de PDF — referencia directa para el nuevo método |
| `lib/services/pdf_export_service.dart:62-87` | `_ticketBlock()` | Método privado que renderiza un ticket en PDF — reusable |
| `lib/services/ticket_formatter.dart:14-83` | `asReceiptLines()` | Formateo de ticket — usado por PDF y por impresora |
| `lib/application/providers.dart:43-45` | `pdfExportServiceProvider` | Ya expuesto, sin cambios necesarios |
