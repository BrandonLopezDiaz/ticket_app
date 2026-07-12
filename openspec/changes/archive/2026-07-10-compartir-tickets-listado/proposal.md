# Propuesta: Compartir tickets desde el listado

## Intención

Agregar una acción rápida para compartir un ticket ya generado desde el listado principal, sin abrir el detalle ni alterar los flujos actuales de impresión, eliminación, filtrado, navegación y CRUD.

## Alcance

### Incluido
- Botón compacto de compartir al lado izquierdo de cada tarjeta/fila de ticket en modo normal.
- Compartir un ticket individual como PDF usando la capacidad existente de `printing`/`Printing.sharePdf()`.
- Ocultar la acción de compartir en modo eliminación, igual que la acción de imprimir.
- Mantener el estilo visual Bento/parrot y el comportamiento actual de selección/eliminación.

### Fuera de alcance
- No agregar `share_plus` ni nuevas dependencias.
- No compartir texto plano, múltiples tickets seleccionados ni todos los tickets desde esta acción.
- No cambiar el formato fiscal/visual del recibo, la impresión Bluetooth ni el flujo de exportación masiva existente.

## Comportamiento visible

En el listado, cada ticket mostrará un ícono de compartir a la izquierda. Al tocarlo, la app generará el PDF de ese ticket y abrirá la hoja nativa de compartir del sistema. En modo eliminación, ese botón desaparece para evitar conflictos con el checkbox de selección.

## Capacidades

### Nuevas capacidades
- `ticket-sharing`: Compartir un ticket individual generado desde el listado mediante PDF.

### Capacidades modificadas
- Ninguna; no existen specs base en `openspec/specs/` para modificar.

## Enfoque técnico

Reutilizar `PdfExportService.exportAndShare()` como referencia y agregar soporte para PDF individual reutilizando el formateo existente de tickets. En `HomeScreen`, pasar un callback `onShare` a `_TicketCard` y ubicar un `IconButton` compacto antes del contenido expandido. La acción se renderiza solo cuando `deleteMode == false`.

## Áreas afectadas

| Área | Impacto | Descripción |
|------|---------|-------------|
| `lib/presentation/screens/home_screen.dart` | Modificado | Botón izquierdo, callback y flujo de compartir desde tarjeta. |
| `lib/services/pdf_export_service.dart` | Modificado | Generación/compartir PDF de un ticket individual. |
| `test/configurable_secret_business_phones_test.dart` | Modificado | Cobertura de botón, modo eliminación y ancho angosto. |

## Riesgos

| Riesgo | Probabilidad | Mitigación |
|--------|--------------|------------|
| Layout apretado en 320dp | Media | Botón compacto, `Expanded` existente y prueba widget angosta. |
| Conflicto con selección masiva | Baja | Ocultar compartir durante modo eliminación. |
| Latencia al generar PDF | Baja | PDF individual pequeño; feedback visual si hiciera falta. |

## Rollback

Revertir el callback/botón en `HomeScreen` y el método de PDF individual en `PdfExportService`; no hay migraciones, datos persistidos ni dependencias nuevas que retirar.

## Criterios de éxito

- [ ] El usuario puede compartir un ticket individual desde el listado.
- [ ] El botón aparece a la izquierda solo en modo normal.
- [ ] El modo eliminación, impresión, filtros y navegación siguen funcionando.
- [ ] No se agregan dependencias ni permisos Android.

## Ronda de preguntas para revisión

- Supuesto: la primera versión comparte solo PDF individual. Si necesitás texto plano o selección múltiple, eso será otro cambio.
