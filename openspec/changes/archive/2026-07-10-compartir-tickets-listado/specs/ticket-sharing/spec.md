# Especificación: Compartir tickets desde el listado

## Propósito

Definir el comportamiento para compartir un ticket individual ya generado desde el listado principal como PDF, sin modificar los flujos existentes de impresión, filtros, navegación, CRUD ni eliminación masiva.

## Requirements

### Requirement: Compartir ticket individual como PDF

El sistema MUST permitir compartir un ticket individual desde su tarjeta/fila del listado usando un PDF generado con el formato de ticket existente. El sistema MUST NOT agregar dependencias, permisos ni formatos alternativos para esta capacidad.

#### Scenario: Compartir desde una tarjeta en modo normal

- GIVEN el usuario ve el listado de tickets en modo normal
- WHEN toca la acción de compartir de un ticket específico
- THEN el sistema genera un PDF solo para ese ticket
- AND abre la hoja nativa de compartir con ese PDF

#### Scenario: Compartir no altera otros flujos del listado

- GIVEN el usuario comparte un ticket desde el listado
- WHEN vuelve al listado después de cerrar la hoja de compartir
- THEN los filtros, la navegación al detalle, el CRUD de tickets y la impresión siguen disponibles sin cambios visibles

### Requirement: Ubicación y convivencia de acciones en la tarjeta

El sistema MUST mostrar la acción de compartir en el lado izquierdo de cada tarjeta/fila de ticket en modo normal. El sistema SHOULD mantener el contenido principal legible en pantallas angostas y MUST preservar la acción de imprimir existente.

#### Scenario: Acción ubicada a la izquierda

- GIVEN una tarjeta/fila de ticket en modo normal
- WHEN se renderiza el listado
- THEN la acción de compartir aparece antes del contenido principal del ticket
- AND la acción de imprimir permanece disponible sin cambiar su propósito

#### Scenario: Pantalla angosta sin desbordes críticos

- GIVEN un ancho angosto de pantalla
- WHEN se muestran compartir, contenido del ticket e imprimir en una misma fila/tarjeta
- THEN el contenido principal se adapta sin desbordes críticos
- AND las acciones conservan un área táctil usable y etiqueta accesible

### Requirement: Modo eliminación sin conflicto de selección

El sistema MUST ocultar o deshabilitar la acción de compartir mientras el listado está en modo eliminación para evitar conflictos con la selección de tickets. El sistema MUST preservar el comportamiento actual de selección y eliminación.

#### Scenario: Compartir oculto en modo eliminación

- GIVEN el usuario activa el modo eliminación en el listado
- WHEN se renderizan las tarjetas/filas de tickets
- THEN la acción de compartir no está disponible
- AND el control de selección ocupa la interacción principal sin conflicto

#### Scenario: Salir de modo eliminación restaura compartir

- GIVEN el listado estaba en modo eliminación
- WHEN el usuario sale de ese modo
- THEN la acción de compartir vuelve a mostrarse en el lado izquierdo de cada tarjeta/fila
- AND las selecciones de eliminación no disparan acciones de compartir
