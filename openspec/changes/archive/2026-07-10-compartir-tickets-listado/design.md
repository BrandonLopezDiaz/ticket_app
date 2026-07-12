# Diseño: Compartir tickets desde el listado

## Enfoque técnico

Agregar una acción por tarjeta para compartir un ticket individual como PDF desde `HomeScreen`, reutilizando `pdfExportServiceProvider` y el paquete `printing` ya instalado. No se agregan dependencias, permisos ni pantallas nuevas. El cambio se limita al listado, al servicio PDF y a pruebas enfocadas en UI/flujo.

## Decisiones de arquitectura

| Decisión | Opción elegida | Alternativas | Rationale |
|---|---|---|---|
| Formato compartido | PDF individual generado por `PdfExportService` | Texto plano con `share_plus`; selector de formato | PDF conserva el recibo monospace, evita dependencia nueva y usa `Printing.sharePdf()` existente. |
| Punto de entrada UI | Botón izquierdo dentro de `_TicketCard` | AppBar, detalle, menú contextual | Cumple el requerimiento de acción por ticket en listado y mantiene alcance acotado. |
| Modo eliminación | Ocultar compartir e imprimir; mostrar solo checkbox | Mantener acciones deshabilitadas | Reduce conflicto táctil y replica el patrón actual de impresión. |
| Feedback | SnackBar + bloqueo local de doble tap durante exportación | Diálogo modal persistente | El PDF de un ticket es liviano; SnackBar encaja con `_showMessage()` y evita UI nueva pesada. |

## Flujo de datos

```
Usuario toca compartir
  → _TicketCard.onShare
  → _HomeScreenState._shareTicket(ticket)
  → ref.read(pdfExportServiceProvider).exportAndShare(ticket)
  → PdfExportService.exportSingleTicket(ticket)
  → Printing.sharePdf(bytes, filename)
  → SnackBar de éxito/error en HomeScreen
```

`exportAndShare` debe aceptar un `Ticket` individual. Si se preserva compatibilidad interna para exportar todos los tickets, separar nombres: `exportAllTickets(List<Ticket>)`, `exportSingleTicket(Ticket)` y `shareTicket(Ticket)`/`exportAndShare(Ticket)`, evitando ambigüedad con el método actual que comparte todos.

## Cambios por archivo

| Archivo | Acción | Descripción |
|---|---|---|
| `lib/presentation/screens/home_screen.dart` | Modificar | Leer `pdfExportServiceProvider`, agregar `_shareTicket(Ticket)`, pasar `onShare` a `_TicketCard`, renderizar botón izquierdo. |
| `lib/services/pdf_export_service.dart` | Modificar | Agregar exportación PDF de un solo ticket reutilizando `_ticketBlock()` y `TicketFormatter.asReceiptLines(width: 42)`. |
| `test/configurable_secret_business_phones_test.dart` | Modificar | Agregar pruebas widget del botón, modo eliminación, ancho 320dp y override del servicio PDF si se habilita inyección testeable. |

## Diseño UI

Modo normal, layout Bento/parrot:

```
┌────────────────────────────────────────────┐
│ [share] [Folio ...        $Total] [print] │
│         Cliente                            │
│         Fecha                              │
│         Primer producto                    │
└────────────────────────────────────────────┘
```

- Insertar `IconButton`/`IconButton.filledTonal` compacto antes del `Expanded` de contenido, con `Icons.share_outlined`, tooltip `Compartir ticket` y área táctil Material mínima.
- Mantener `IconButton.filledTonal` de imprimir a la derecha.
- En 320dp, conservar `Expanded`, `Flexible`, `maxLines: 1` y `TextOverflow.ellipsis`; el botón izquierdo no debe forzar overflow horizontal.
- En modo eliminación, reemplazar el espacio izquierdo por `Checkbox` y no renderizar compartir ni imprimir:

```
[checkbox] [contenido expandido]
```

## Interfaces / contratos

```dart
Future<PdfExportResult> exportSingleTicket(Ticket ticket);
Future<PdfExportResult> exportAndShare(Ticket ticket);
Future<void> _shareTicket(Ticket ticket);
```

`_shareTicket` debe ignorar taps mientras comparte mediante un estado local como `_sharingTicketId`, limpiar el estado en `finally`, validar `mounted` antes de SnackBar y mostrar:

- Inicio: deshabilitar solo el botón del ticket en curso; opcionalmente cambiar icono por `SizedBox` con `CircularProgressIndicator` pequeño.
- Éxito: `Ticket compartido.`
- Error: `Error al compartir: $error`

## Estrategia de pruebas

| Capa | Qué probar | Enfoque |
|---|---|---|
| Widget | El ícono `Icons.share_outlined` aparece en modo normal por tarjeta | Extender grupo `HomeScreen redesigned layout`. |
| Widget | El ícono desaparece al activar `Eliminar` | Reutilizar prueba de narrow/delete mode. |
| Widget | Layout 320dp no desborda con compartir + imprimir | Configurar `tester.view.physicalSize = Size(320, 640)` y validar sin excepciones. |
| Widget/flujo | Tap en compartir invoca el servicio PDF y muestra feedback | Override/inyección testeable del `pdfExportServiceProvider` si el servicio permite fake. |
| Servicio | PDF individual genera bytes no vacíos y nombre `ticket_<folio>.pdf` | Test unitario si `Printing.sharePdf` puede aislarse; si no, verificar `exportSingleTicket`. |

Verificación manual: `flutter test` y, si está disponible, `flutter analyze`.

## Migración / despliegue

No requiere migración, permisos, cambios de Hive ni dependencias nuevas. Rollback: retirar el callback/botón de `HomeScreen` y los métodos individuales de `PdfExportService`.

## Preguntas abiertas

- Ninguna bloqueante.
