# Tareas: Compartir tickets desde el listado

## Review Workload Forecast

| Campo | Valor |
|-------|-------|
| Líneas estimadas cambiadas | ~120–150 |
| Riesgo de presupuesto de 400 líneas | Bajo |
| PR encadenados recomendados | No |
| Estrategia de entrega | single-pr |
| División sugerida | PR único |

Decision needed before apply: No
Chained PRs recommended: No
Chain strategy: size-exception
400-line budget risk: Low

## Fase 1: Servicio PDF — ticket individual

- [x] 1.1 Agregar `exportSingleTicket(Ticket)` en `PdfExportService` que genere PDF de un solo ticket reutilizando `_ticketBlock()` y asigne nombre `ticket_<folio>.pdf`
- [x] 1.2 Agregar `exportAndShare(Ticket)` que llame a `exportSingleTicket` + `Printing.sharePdf(bytes, filename)`

## Fase 2: UI del listado — botón compartir

- [x] 2.1 Agregar import de `pdfExportServiceProvider` en `home_screen.dart`
- [x] 2.2 Agregar `_shareTicket(Ticket)` en `_HomeScreenState`: leer `ref.read(pdfExportServiceProvider).exportAndShare(ticket)`, SnackBar éxito/error, field `_sharingTicketId` para debounce de doble tap
- [x] 2.3 Agregar callback `onShare` a `_TicketCard`, pasando `() => _shareTicket(ticket)` desde `build`
- [x] 2.4 Renderizar `IconButton` con `Icons.share_outlined` a la izquierda del `Expanded` en `_TicketCard.build`, tooltip `Compartir ticket`, condicional a `!deleteMode`

## Fase 3: Pruebas

- [x] 3.1 Widget test: verificar que `Icons.share_outlined` aparece por tarjeta en modo normal
- [x] 3.2 Widget test: verificar que compartir desaparece al activar modo eliminación
- [x] 3.3 Widget test: layout 320dp no desborda con compartir + imprimir + contenido
- [x] 3.4 Ejecutar `flutter test` y `flutter analyze` — sin regresiones ni warnings

## Fase 4: Verificación visual

- [x] 4.1 Verificación manual en pantalla angosta (320dp) con 1+ tickets: botón compartir visible, tooltip funcional, modo eliminación lo oculta
