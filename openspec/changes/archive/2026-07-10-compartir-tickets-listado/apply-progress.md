# Progreso de aplicación: Compartir tickets desde el listado

## Estado

Aplicación completada en modo estándar. Remediación de bloqueadores de verificación completada. Strict TDD no está activo para este proyecto.

## Tareas completadas

- [x] 1.1 `PdfExportService.exportSingleTicket(Ticket)` genera un PDF individual usando `_ticketBlock()` y nombre `ticket_<folio>.pdf`.
- [x] 1.2 `PdfExportService.exportAndShare(Ticket)` comparte el PDF individual con `Printing.sharePdf()`.
- [x] 2.1 `HomeScreen` usa `pdfExportServiceProvider` mediante los providers existentes.
- [x] 2.2 `_shareTicket(Ticket)` agrega feedback, manejo de error y debounce local con `_sharingTicketId`.
- [x] 2.3 `_TicketCard` recibe `onShare` desde el listado.
- [x] 2.4 `_TicketCard` muestra `Icons.share_outlined` a la izquierda en modo normal y lo oculta en modo eliminación.
- [x] 3.1 Prueba widget para acción visible en modo normal.
- [x] 3.2 Prueba widget para acción oculta en modo eliminación.
- [x] 3.3 Prueba widget de ancho 320dp sin overflow crítico.
- [x] 3.4 `flutter test` y `flutter analyze` ejecutados con resultado exitoso después de la remediación.
- [x] 4.1 Validación práctica cubierta por prueba 320dp: compartir visible, impresión preservada y modo eliminación oculta compartir.

## Remediación de bloqueadores de verificación

- [x] Se agregó `image` como dependencia directa en `pubspec.yaml` para resolver `depend_on_referenced_packages` en `lib/services/printer_service.dart` sin cambiar el flujo de impresión.
- [x] Se agregó inyección mínima de `PdfShareCallback` en `PdfExportService` para probar el flujo `exportAndShare(Ticket)` sin invocar el canal/plataforma de `Printing.sharePdf()`.
- [x] Se agregó prueba de servicio que genera bytes PDF no vacíos, escribe `ticket_<folio>.pdf` y verifica que el flujo de compartir reciba los mismos bytes y el nombre esperado.
- [x] Se agregó prueba widget que activa modo eliminación, confirma que compartir se oculta, cancela el modo y confirma que `Icons.share_outlined` reaparece.

## Evidencia de unidad de trabajo

| Evidencia | Resultado |
|---|---|
| Prueba enfocada | `flutter test test/configurable_secret_business_phones_test.dart` → exit 0, 20 tests pasaron. |
| Prueba completa | `flutter test` → exit 0, 20 tests pasaron. |
| Análisis | `flutter analyze` → exit 0, sin issues. |
| Runtime/harness | `PdfExportService` se prueba con directorio de documentos simulado y `PdfShareCallback` inyectado: valida bytes PDF no vacíos, archivo `ticket_1.pdf`, escritura en disco y nombre/bytes enviados al flujo de compartir sin invocar canal nativo. |
| Rollback | Revertir `pubspec.yaml`, `pubspec.lock`, `lib/services/pdf_export_service.dart`, `test/configurable_secret_business_phones_test.dart` y este estado OpenSpec. No hay migraciones, permisos, UI de exportación masiva ni `share_plus`. |

## Archivos modificados

- `lib/services/pdf_export_service.dart` — agrega exportación y compartido de ticket individual sin eliminar exportación de todos los tickets.
- `lib/presentation/screens/home_screen.dart` — agrega acción de compartir por tarjeta, feedback y ocultamiento en modo eliminación.
- `test/configurable_secret_business_phones_test.dart` — agrega cobertura widget para visibilidad, flujo fake y ancho 320dp.
- `pubspec.yaml` / `pubspec.lock` — registran `image` como dependencia directa usada por `PrinterService`.
- `openspec/changes/compartir-tickets-listado/tasks.md` — marca tareas completadas.
- `openspec/changes/compartir-tickets-listado/state.yaml` — registra fase apply completada.

## Desviaciones

Ninguna funcional. La hoja nativa de compartir no se invoca en prueba automatizada; se valida mediante callback inyectado que recibe los bytes y nombre que `Printing.sharePdf()` recibiría en runtime.

## Riesgos restantes

- Ninguno conocido. `flutter test` y `flutter analyze` pasan en esta ejecución.
