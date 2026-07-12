# Definición del producto: Ticko

Este documento define la visión funcional de **Ticko**: una aplicación Android para crear, exportar e imprimir tickets térmicos de forma rápida, comenzando con un producto público simple y escalando hacia cuenta opcional, suscripción Pro y, en una fase posterior, operación empresarial con web administrativa multiempresa.

> **Alcance del documento:** esta es una definición de producto y planificación. No describe implementación Flutter, infraestructura backend ni diseño técnico detallado. Su objetivo es ser fuente de verdad para propuestas, especificaciones y diseños posteriores.

## 1. Resumen ejecutivo

Ticko debe evolucionar desde una aplicación local orientada a una empresa específica hacia un producto genérico para pequeños negocios. La primera versión pública debe resolver bien el caso principal: crear tickets en segundos, imprimir en impresoras térmicas Bluetooth de 58 mm, exportar PDF/PNG y funcionar sin cuenta obligatoria.

La estrategia pública queda definida como **Gratis + Cuenta + Pro**:

- **Gratis:** uso local sin cuenta, límites simples, sin límite de creación de tickets.
- **Cuenta:** cuenta gratuita opcional para recuperación de productos/configuración, sin subir tickets a la nube.
- **Pro:** suscripción pagada con almacenamiento cloud completo, recuperación entre dispositivos, reportes simples y capacidades avanzadas.

El modo empresarial/empleado queda fuera del producto público inicial y se planifica como fase futura con contratación manual, web administrativa, control por empresa/sucursal, auditoría y sincronización.

## 2. Identidad de marca y tienda

| Elemento | Decisión |
|---|---|
| Nombre del producto/app | **Ticko** |
| Nombre en Play Store | **Ticko POS: Tickets rápidos** |
| Etiqueta bajo el ícono | **Ticko** |
| Frase promocional | **Crea e imprime tickets en segundos.** |
| Logo base | `mockups/Logo/Loro_Ticko.png` |

La identidad visual futura debe partir de estos elementos. La V1 no debe mantener hardcoding visible de una empresa específica.

El uso de **POS** en el nombre de tienda debe posicionarse como punto de venta ligero para creación e impresión de tickets. La ficha, onboarding y textos legales deben aclarar que Ticko no procesa pagos, no cobra con tarjeta, no emite facturas fiscales y no certifica cumplimiento tributario.

## 3. Usuarios objetivo

| Usuario | Necesidad principal | Contexto de uso |
|---|---|---|
| Negocio pequeño sin cuenta | Crear, imprimir y exportar tickets sin registro | Operación local, rápida y de bajo costo |
| Negocio pequeño con cuenta | Recuperar productos/configuración y obtener límites superiores | Uso individual con respaldo mínimo de configuración |
| Negocio Pro | Operar con más productos, plantillas, reportes y recuperación completa | Uso frecuente con suscripción y nube |
| Administrador empresarial futuro | Controlar empresas, sucursales, catálogos, empleados, reportes y dispositivos | Plataforma web multiempresa |
| Empleado operativo futuro | Emitir tickets bajo reglas de empresa sin administrar precios ni productos | App móvil activada en modo empleado |

## 4. Planes públicos: Gratis + Cuenta + Pro

### 4.1 Matriz de planes públicos

| Capacidad | Gratis | Cuenta | Pro |
|---|---:|---:|---:|
| Cuenta obligatoria | No | Sí, opcional y gratuita | Sí, suscripción pagada |
| Límite de productos | **15 productos** | **25 productos** | Productos visibles ilimitados almacenados en DB |
| Retención de tickets | 3 meses local | 6 meses local | Indefinida en cloud mientras la suscripción esté activa |
| Creación de tickets | Sin límite de conteo | Sin límite de conteo | Sin límite de conteo |
| Plantillas | 2 plantillas | 3 plantillas | **20 plantillas** |
| Templates iniciales | Compacta y detallada | 3 variaciones predefinidas | 20 variaciones avanzadas |
| Almacenamiento de tickets | Local solamente | Local solamente | Cloud para tickets, productos y configuración |
| Respaldo cloud | No | Productos/configuración para recuperación | Recuperación completa en otro dispositivo |
| Exportación | PDF/PNG básico | PDF/PNG con datos guardados de cuenta | PDF/PNG, plantillas avanzadas, exportación masiva/histórica |
| Dispositivos activos | Local por instalación | 1 dispositivo activo | 3 dispositivos activos |
| Reportes | No | No | Reportes simples en app |
| Monetización / suscripción | No aplica | No aplica | **Google Play Billing** para funciones digitales públicas |

### 4.2 Reglas del plan Gratis

- No requiere cuenta.
- Permite crear tickets sin límite de conteo.
- Permite hasta **15 productos**.
- Conserva tickets localmente durante 3 meses.
- Ofrece 2 plantillas: compacta y detallada.
- Permite exportación básica a PDF y PNG.
- Los tickets son locales; no hay sincronización ni recuperación cloud.
- El usuario puede eliminar tickets y borrar datos locales.

### 4.3 Reglas del plan Cuenta

- Es una cuenta gratuita opcional.
- Permite hasta **25 productos**.
- Conserva tickets localmente durante 6 meses.
- Ofrece 3 plantillas.
- Permite crear tickets sin límite de conteo.
- Guarda en cloud productos y configuración solo para recuperación.
- Los tickets permanecen locales; no se almacenan en cloud en este plan.
- Permite PDF/PNG con datos guardados de cuenta.
- Permite 1 dispositivo activo.
- Si el límite de dispositivo activo se alcanza, el usuario puede cerrar sesión o remover un dispositivo anterior desde la app, con confirmación.

### 4.4 Reglas del plan Pro

- Es una suscripción pagada para funciones digitales públicas gestionada con **Google Play Billing**.
- Guarda tickets, productos y configuración en cloud.
- Mantiene retención cloud indefinida mientras la suscripción esté activa.
- Permite productos visibles ilimitados almacenados en DB.
- Ofrece **20 plantillas**.
- Permite recuperación completa en otro dispositivo.
- Permite 3 dispositivos activos.
- Incluye reportes simples en app: ventas por día, por producto y por método de pago.
- Incluye PDF/PNG, plantillas avanzadas y exportación masiva/histórica.

### 4.5 Vencimiento, baja y eliminación de cuenta

| Escenario | Regla |
|---|---|
| Pro expira | La cuenta vuelve a límites de Cuenta. |
| Historial visible tras expirar Pro | Queda limitado a 6 meses. |
| Datos Pro anteriores | Se congelan hasta 1 año. |
| Exportación tras expirar Pro | Se ofrece una ventana de exportación/descarga durante el año de gracia, con reintentos si una descarga falla. |
| Renovación de Pro | Restaura acceso completo y reinicia la retención Pro. |
| Sin renovación por 1 año | Los datos cloud Pro se eliminan permanentemente. |
| Eliminación voluntaria de Cuenta/Pro | Ventana de recuperación de **30 días** antes de eliminación permanente. |
| Usuario Gratis local | Puede borrar datos locales desde la app. |

La exportación de datos Pro durante el año de gracia debe entenderse como una **ventana de exportación**, no como un único intento técnico. Si la descarga falla, el usuario debe poder reintentar mientras el periodo siga vigente.

### 4.6 Downgrade Pro → Cuenta

Cuando Pro vence, se cancela o pierde derecho de acceso, la experiencia visible vuelve a reglas de Cuenta, pero los datos Pro no se destruyen inmediatamente salvo solicitud expresa de eliminación.

| Elemento Pro excedente | Regla al bajar a Cuenta |
|---|---|
| Productos sobre 25 | Quedan congelados/no editables hasta renovar Pro o exportar; no se eliminan antes del año de gracia. |
| Plantillas sobre 3 | Quedan congeladas/no seleccionables; tickets históricos conservan la plantilla con la que fueron emitidos. |
| Reportes Pro | Se ocultan; solo vuelven al renovar Pro. |
| Exportación masiva/histórica | Se limita a la ventana de exportación del año de gracia. |
| Dispositivos sobre 1 | El usuario debe elegir un dispositivo activo principal para continuar como Cuenta. |
| Tickets cloud anteriores | Quedan congelados; solo se muestran los últimos 6 meses como Cuenta, salvo exportación o renovación. |

### 4.7 Estados de suscripción Pro

| Estado | Acceso esperado |
|---|---|
| `active` | Acceso Pro completo. |
| `canceled` con periodo vigente | Acceso Pro hasta la fecha de expiración pagada. |
| `grace period` | Acceso Pro temporal mientras Google reintenta el pago, según configuración Play Billing. |
| `on hold` | Beneficios Pro suspendidos; se aplica experiencia Cuenta hasta resolver pago. |
| `paused` | Beneficios Pro suspendidos durante la pausa. |
| `expired` | Downgrade a Cuenta y empieza el año de gracia de datos Pro. |
| `revoked` / reembolsado | Quitar acceso Pro inmediatamente, aplicar experiencia Cuenta y congelar datos Pro bajo las mismas reglas de gracia/exportación que una expiración normal, sin extender beneficios Pro. |

## 5. Tickets, folios y ciclo de vida

### 5.1 Creación e inmutabilidad

- En los modos públicos Gratis, Cuenta y Pro, los tickets generados son inmutables: no se pueden editar después de crearse.
- Los usuarios públicos sí pueden eliminar tickets.
- No hay límite público de cantidad de tickets creados; los límites públicos son de historial, retención, productos, plantillas y capacidades.
- Los descuentos quedan fuera de V1 y se consideran función futura.

### 5.2 Eliminación y retención

| Plan | Eliminación manual | Retención automática |
|---|---|---|
| Gratis | Borra directamente | 3 meses local |
| Cuenta | Papelera temporal por **30 días** | 6 meses local |
| Pro | Papelera temporal por **30 días** | Indefinida en cloud mientras esté activo |

Antes de una eliminación automática por retención en Gratis o Cuenta, Ticko debe avisar con 7 días de anticipación y ofrecer exportación. Cuando la retención elimina tickets, debe borrar todos los rastros locales relacionados y no conservar resúmenes agregados.

Si el usuario no abre la app, bloquea notificaciones o está sin conexión durante el aviso, Ticko debe mostrar el aviso pendiente al siguiente inicio antes de ejecutar limpieza destructiva cuando sea técnicamente posible. Si el plazo ya venció, debe informar que existen tickets vencidos y ofrecer exportación antes de borrar.

En Pro, cuando el usuario elimina manualmente un ticket, el detalle del ticket se elimina según la política del plan, pero debe conservarse un registro mínimo sin detalle comercial para auditoría: folio, fecha, estado eliminado, origen de eliminación y referencia interna. Los folios eliminados no se reutilizan.

### 5.3 Campos, cálculo y pagos

- Métodos de pago V1: efectivo, tarjeta y transferencia.
- El pago mixto queda diferido.
- Los precios se capturan como precios finales con impuesto incluido.
- Si IVA/impuesto está habilitado, Ticko calcula y muestra el desglose correspondiente.

### 5.4 Folios

| Contexto | Regla de folio |
|---|---|
| Gratis | Folio local por dispositivo |
| Cuenta | Folio local por dispositivo |
| Pro | Folio por cuenta |
| Modo empleado futuro | Folio definido por backend según sucursal/empleado/reglas |

Los folios no deben reutilizarse. Al reinstalar, restaurar cuenta, cambiar de dispositivo o bajar de Pro a Cuenta, Ticko debe conservar un namespace de folio por modo para evitar colisiones: local por dispositivo en Gratis/Cuenta, cuenta en Pro y backend por sucursal/empleado en modo empleado.

## 6. Plantillas y recibos

V1 usará variaciones predefinidas de tickets térmicos con campos configurables. No incluye diseñador drag-and-drop.

En Pro, las 20 plantillas deben entenderse principalmente como **configuraciones guardadas** de plantillas existentes, no como 20 diseños visuales completamente distintos. Ejemplos: una configuración con logo, otra sin logo, una con ciertos productos/artículos sugeridos, variaciones de encabezado, pie, textos y opciones del ticket. Los productos/artículos guardados en la configuración funcionan como sugerencias rápidas para elegir, no se agregan automáticamente al ticket.

Las estructuras de recibo serán similares, pero podrán variar por:

- Layout general.
- Logo y encabezado.
- Estilo de lista de productos.
- Énfasis de totales.
- Pie de ticket.
- Extras futuros como QR o código de barras.

| Plan | Plantillas |
|---|---:|
| Gratis | 2: compacta y detallada |
| Cuenta | 3 |
| Pro | **20 plantillas** |

## 7. Impresión y exportación

### 7.1 Impresión

- V1 soporta impresoras térmicas Bluetooth de **58 mm**.
- La configuración de anchos u opciones adicionales queda para una fase futura, principalmente para empresa/empleado/web admin.
- La compatibilidad debe priorizar impresoras térmicas Bluetooth comunes en Android.

### 7.2 Exportación

| Plan | Exportación |
|---|---|
| Gratis | PDF/PNG básico |
| Cuenta | PDF/PNG con datos guardados de cuenta |
| Pro | PDF/PNG, plantillas avanzadas y exportación masiva/histórica |
| Empresa futura | Reportes y datos exportables desde web admin, incluyendo **Excel/CSV** |

## 8. Cuenta, dispositivos y privacidad

- Gratis, Cuenta y Pro no requieren PIN ni bloqueo biométrico obligatorio.
- Cuenta y Pro deben permitir eliminación de cuenta/datos desde la app, conforme a expectativas de Play Store y privacidad.
- La eliminación de cuenta debe cubrir datos cloud controlados por Ticko y definir explícitamente qué ocurre con datos locales, archivos temporales, respaldos Android y archivos ya compartidos/exportados por el usuario.
- La ventana de 30 días es una eliminación programada: los datos no deben usarse para operación ordinaria durante ese periodo y el usuario puede cancelar la solicitud antes del vencimiento.
- Si Cuenta o Pro alcanzan su límite de dispositivos activos, el usuario debe poder remover o cerrar sesión de un dispositivo anterior desde la app, con confirmación clara.
- La cuenta pública no debe confundirse con modo empleado: la cuenta pública pertenece al negocio individual; el modo empleado pertenece a una empresa administrada.

## 9. Empresa, web admin y multi-tenant futuro

La línea empresarial es un producto futuro con contrato/manual comercial separado de Play Store. No forma parte de la suscripción pública Pro.

### 9.1 Jerarquía empresarial

La jerarquía base será:

**Empresa → Sucursal → Empleados / Catálogos / Precios / Plantillas / Tickets**

Ejemplo: Empresa Turbo Gas, Sucursal Cancún.

Cada sucursal tendrá sus propios productos y precios. No debe existir visibilidad cruzada entre empresas.

### 9.2 Roles

| Rol | Alcance |
|---|---|
| Superadmin Ticko | Administración global de la plataforma, soporte y tenants |
| Administrador de empresa | Gestiona todas las sucursales, empleados, catálogos, plantillas y reportes de su empresa |
| Administrador de sucursal | Gestiona solo la sucursal asignada |
| Empleado operativo | Emite tickets según reglas, sin administrar productos, precios ni configuración |

### 9.3 Reportes empresariales iniciales

La web administrativa empresarial debe contemplar inicialmente:

- Ventas por día.
- Ventas por hora.
- Ventas por empleado.
- Ventas por sucursal.
- Ventas por método de pago.
- Ventas por producto.
- Productos más vendidos.
- Detalle de tickets.
- Tickets reportados.
- Cancelados aprobados.
- Cancelaciones denegadas.
- Tickets desincronizados.
- Tickets pendientes de sincronizar.

Los reportes deben ser exportables a **Excel/CSV**. Turnos y cortes de caja quedan fuera del alcance inicial y se consideran función futura.

## 10. Modo empleado empresarial futuro

### 10.1 Activación y acceso

Flujo decidido:

1. El gerente registra o aprueba primero el dispositivo de empresa en la web administrativa.
2. El gerente genera un token de activación para modo empleado y entrega el código/PIN correspondiente.
3. El empleado activa modo empleado en la app móvil.
4. El código de activación es de un solo uso y queda vinculado por defecto a empleado/dispositivo.
5. El gerente puede revocar una activación anterior y generar un nuevo token.

La empresa puede habilitar una regla para que empleados usen otro dispositivo registrado de la misma compañía. Si está habilitada, cualquier empleado puede operar en otro dispositivo registrado cuando sea necesario. Si está deshabilitada, cada empleado queda limitado a su dispositivo asignado.

En uso compartido, el empleado debe autenticarse con su identidad/PIN antes de operar. La sesión debe mostrar claramente qué empleado está activo, permitir cambio/cierre de sesión y auditar empleado vendedor + dispositivo usado. El token de activación del dispositivo, la identidad del empleado y el PIN son conceptos separados.

### 10.2 PIN y bloqueo

- El modo empleado requiere PIN por control empresarial.
- Después de 5 intentos fallidos, la app debe bloquear el acceso por 15 minutos.
- El PIN debe poder restablecerse desde web admin o por un gerente autorizado.

### 10.3 Frescura de datos y sincronización

- Catálogo, precios y reglas del empleado tienen vigencia de 12 horas desde la última sincronización exitosa.
- Después de 12 horas, antes de generar un ticket, la app debe intentar sincronizar.
- Si la sincronización falla, debe mostrar una advertencia y requerir confirmación.
- Después de 72 horas sin sincronización exitosa, la app debe bloquear la creación de tickets en modo empleado hasta recuperar comunicación con el servidor.
- La empresa podrá configurar una política más estricta: permitir con advertencia, bloquear después de 12 horas o definir un máximo menor al límite global de 72 horas.

Texto sugerido:

> No pudimos actualizar la información con el servidor. Los precios o productos podrían no estar actualizados. Puedes generar el ticket con la última información descargada, pero quedará marcado como emitido sin sincronización reciente. ¿Deseas continuar?

Si el empleado confirma después de una falla de sincronización, el ticket debe marcarse como **ticket desincronizado** o estado equivalente para revisión/auditoría en web admin.

### 10.4 Auditoría y restricciones operativas

- Todo ticket debe auditar: empleado que vendió, dispositivo usado, sucursal, empresa y estado de sincronización.
- El empleado no puede editar ni eliminar tickets.
- El empleado puede reportar problemas desde el detalle del ticket usando razones configurables.
- Los tickets reportados siguen contando en ventas hasta que un gerente/admin apruebe una resolución.

Estados mínimos para tickets de empleado:

- Pendiente de sincronizar.
- Sincronizado.
- Desincronizado.
- Reportado.
- En revisión.
- Cancelado aprobado.
- Cancelación denegada.

## 11. Configuración remota y actualizaciones

La configuración remota puede controlar:

- Límites por plan.
- Textos legales y promocionales.
- Plantillas habilitadas.
- Razones de reporte.
- Catálogos y precios empresariales.

La configuración remota no debe cambiar lógica crítica de cálculo. Cambios de cálculo, permisos, pantallas o compatibilidad deben pasar por actualización de app.

| Tipo de actualización | Regla |
|---|---|
| Actualización normal | Notificar al usuario. |
| Actualización importante | Notificar a todos los usuarios. |
| Modo empleado con actualización requerida | Puede bloquear acciones operativas hasta completar la actualización. |
| Distribución Play Store | Android App Bundle (AAB), Play App Signing, in-app updates más configuración remota. |

## 12. Requisitos funcionales consolidados

### 12.1 App pública

- Crear tickets con productos, cantidades, precios finales, impuestos/unidades y datos de negocio configurables.
- Imprimir tickets mediante impresoras térmicas Bluetooth de 58 mm.
- Exportar tickets a PDF y PNG según plan.
- Operar sin cuenta en Gratis.
- Aplicar límites por plan: productos, plantillas, retención, dispositivos y capacidades.
- Conservar tickets localmente durante el periodo permitido.
- Avisar 7 días antes de una eliminación automática por retención en Gratis/Cuenta.
- Eliminar rastros locales completos cuando corresponda por retención o borrado local.
- Separar claramente capacidades Gratis, Cuenta, Pro y empresariales.

### 12.2 Web admin futura

- Administrar empresas/tenants sin acceso cruzado.
- Administrar sucursales, empleados, roles, dispositivos y permisos.
- Administrar catálogos, precios, plantillas y reglas por sucursal.
- Generar, consultar y revocar códigos de activación.
- Consultar ventas, tickets, reportes e historial filtrado.
- Configurar razones y flujos de resolución para tickets reportados.
- Exportar reportes a **Excel/CSV**.

## 13. Requisitos no funcionales

| Categoría | Requisito |
|---|---|
| Usabilidad | Crear tickets debe ser rápido y comprensible para usuarios no técnicos. |
| Disponibilidad local | Gratis debe operar sin conexión; empleado debe poder operar dentro de reglas autorizadas. |
| Rendimiento | Impresión y generación de tickets no deben bloquear la operación normal. |
| Compatibilidad | Android primero, impresoras térmicas Bluetooth comunes de 58 mm en V1. |
| Mantenibilidad | Modos, límites y capacidades deben diseñarse como configuración/capabilities, no como condicionales dispersos. |
| Seguridad | Modo empleado y web admin deben aplicar autenticación, autorización y aislamiento por tenant. |
| Privacidad | Cuenta/Pro deben soportar eliminación de cuenta/datos; no debe existir visibilidad cruzada entre empresas. |
| Resiliencia | La sincronización futura debe tolerar fallas de red, reintentos e idempotencia. |
| Cumplimiento comercial | Pro público debe usar **Google Play Billing** para funciones digitales vendidas dentro de la app. |

## 14. Roadmap y gates de salida

### V1 — Gratis local

Objetivo: app pública local lista para pequeños negocios sin cuenta.

Gate de salida:

- Identidad genérica Ticko aplicada en experiencia visible.
- Sin hardcoding visible de empresa específica.
- Límites Gratis definidos: 15 productos, 3 meses de retención, 2 plantillas.
- Plantillas compacta y detallada disponibles.
- Exportación PDF/PNG básica disponible.
- Impresión Bluetooth 58 mm estable.
- Advertencias de retención 7 días antes de eliminación.
- Borrado local de datos disponible.
- Eliminación por retención borra rastros locales completos.

### V1.5 — Cuenta

Objetivo: cuenta opcional gratuita para recuperación básica.

Gate de salida:

- Autenticación implementada.
- Recuperación cloud de productos/configuración.
- Tickets siguen locales en Cuenta.
- Límite de 25 productos y 6 meses de retención aplicado.
- 3 plantillas disponibles.
- Límite de 1 dispositivo activo.
- Flujo para remover/cerrar sesión de dispositivo anterior.
- Eliminación de cuenta/datos con ventana de recuperación de 30 días.

### V2 — Pro

Objetivo: suscripción pública con almacenamiento cloud y capacidades avanzadas.

Gate de salida:

- **Google Play Billing** implementado para la suscripción Pro pública y sus funciones digitales.
- Entitlements Pro confiables.
- Cloud storage para tickets, productos y configuración.
- Retención Pro, vencimiento, gracia de 1 año, exportación y eliminación definidos e implementados.
- 20 plantillas disponibles.
- Reportes simples en app.
- Manejo de 3 dispositivos activos.
- Recuperación completa en otro dispositivo.

### V3 — Web admin y modo empleado empresarial

Objetivo: operación empresarial separada con contrato/manual comercial.

Gate de salida:

- Modelo tenant definido: **Empresa → Sucursal**.
- Web admin funcional para empresa/sucursal/empleados/catálogos/precios/plantillas/tickets.
- Activación de empleado por token de un solo uso.
- PIN de empleado, bloqueo y restablecimiento.
- Sincronización de catálogos/precios/reglas con vigencia de 12 horas.
- Auditoría de empleado, dispositivo, sucursal, empresa y sync state.
- Estados de ticket de empleado implementados.
- Reportes empresariales iniciales y exportación **Excel/CSV**.
- Política de dispositivos empresariales implementada.

## 15. Recomendación de repositorio

Mantener y evolucionar el repositorio actual para la app móvil Android pública: Gratis, Cuenta y Pro. Crear la web administrativa y backend multi-tenant como proyecto separado o monorepo planificado cuando se apruebe la fase empresarial.

### 15.1 Backend recomendado

Para Cuenta, Pro y la futura línea empresarial, el backend recomendado queda definido como:

| Componente | Decisión |
|---|---|
| API backend | **Django REST Framework** |
| Base de datos | **PostgreSQL** |
| Multi-tenancy inicial | Tenant por columna/campo (`company_id`, `branch_id`) con permisos, filtros obligatorios e índices adecuados |
| Web admin | Proyecto web separado o monorepo planificado, consumiendo el backend Django |
| Diagnóstico/notificaciones móviles | Firebase opcional para Crashlytics, Analytics o FCM si se decide más adelante |

Justificación técnica:

- PostgreSQL encaja con el modelo relacional de Ticko: empresas, sucursales, empleados, productos, precios, tickets, dispositivos, reportes y auditoría.
- Django REST Framework permite centralizar reglas de negocio, permisos, validaciones, sincronización y auditoría.
- El enfoque tenant por columna es más simple para iniciar que separar schemas por empresa, siempre que se diseñen filtros obligatorios, pruebas de aislamiento e índices desde el principio.
- La app Flutter debe seguir siendo offline-first; el backend entra gradualmente para Cuenta, Pro y empresa.

Justificación:

- El repositorio actual ya tiene base funcional: tickets, almacenamiento local, exportación PDF/PNG, impresión Bluetooth y configuración.
- El problema principal para V1 es producto/identidad/límites, no una reescritura completa.
- La web empresarial tiene necesidades diferentes: autenticación, multi-tenancy, APIs, roles, reportes y auditoría.
- Mezclar complejidad empresarial en V1 aumentaría riesgo sin aportar valor inmediato al lanzamiento público.

## 16. Preparación para Google Play / cumplimiento

Esta sección no sustituye asesoría legal ni revisión final de políticas. Su objetivo es convertir los riesgos de publicación en requisitos verificables antes de cada fase.

### 16.1 Decisiones de publicación ya cerradas

- La V1 pública se distribuirá desde Play Store.
- El plan Pro público usará **Google Play Billing** para vender funciones digitales dentro de la app.
- Ticko no debe prometer procesamiento de pagos, cobro con tarjeta, facturación fiscal ni certificación tributaria si solo registra método de pago y genera tickets operativos.
- Ticko genera recibos/tickets operativos; no sustituye facturación electrónica ni garantiza cumplimiento fiscal por país.
- La app está dirigida a propietarios, administradores y operadores de negocios, no a menores.
- La V1 no debe usar permisos amplios de almacenamiento si puede compartir/exportar mediante Android Sharesheet, archivos temporales o selectores del sistema.

### 16.2 Bloqueadores antes de publicar V1 Gratis

- Crear una política de privacidad pública por HTTPS y enlazarla desde Play Store y desde la app.
- Definir responsable legal/desarrollador, correo de soporte y correo de privacidad.
- Crear inventario de datos: datos locales, datos exportados/compartidos, logs, identificadores, diagnósticos y cualquier SDK externo.
- Completar el formulario **Seguridad de los datos** de Play Console según el comportamiento real de la app y sus SDK.
- Definir permisos Bluetooth usados: `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN` cuando aplique, compatibilidad Android anterior y uso de `neverForLocation` si corresponde técnicamente.
- Definir experiencia si el usuario rechaza permisos Bluetooth: explicación contextual, reintento y ruta sin impresión.
- Definir estrategia de exportación PDF/PNG: Android Sharesheet, archivos temporales, limpieza de temporales y advertencia al compartir con apps externas.
- Completar ficha Play Store: descripción breve, descripción completa, icono 512×512, gráfico de funciones, capturas, categoría, soporte, sitio web, URL de privacidad, países, idiomas, contacto, anuncios, clasificación de contenido, público objetivo y limitaciones de impresoras compatibles.
- Definir `applicationId` final, firma de producción, Play App Signing, Android App Bundle, `versionCode`, `versionName`, `targetSdk`, `minSdk`, backups Android y eliminación de endpoints/keys de prueba.
- Preparar plan de pruebas: creación/borrado de tickets, impresión 58 mm, permisos rechazados, offline, exportación, retención, reinstalación, poca memoria y accesibilidad.
- Verificar si la cuenta de desarrollador requiere prueba cerrada con testers antes de producción.

### 16.3 Bloqueadores antes de lanzar Cuenta

- Definir proveedor de autenticación, verificación de correo, recuperación de contraseña, cambio de correo y cierre de sesión.
- Implementar eliminación de cuenta desde la app y también una URL pública web para solicitar eliminación.
- Definir identidad del solicitante, datos eliminados, datos conservados por obligación legal, plazo, notificación de finalización y tratamiento de respaldos.
- La eliminación debe borrar los datos funcionales controlados por Ticko: cuenta, productos, configuración, tickets cloud y archivos internos. Solo podrán conservarse metadatos mínimos necesarios por razones legales, facturación, soporte, seguridad, antiabuso o auditoría, sin conservar contenido de tickets.
- Formular la ventana de 30 días como eliminación programada: la cuenta queda programada para borrado definitivo, no como simple desactivación.
- Durante la ventana de 30 días, los datos no deben usarse para operación ordinaria; el usuario puede cancelar la solicitud antes del vencimiento.
- Definir seguridad de cuenta: límites de intentos, revocación de sesiones, gestión de tokens, cifrado en tránsito/reposo y registros de acceso.
- Preparar credenciales e instrucciones para revisión de Play Console.

### 16.4 Bloqueadores antes de lanzar Pro

- Crear productos de suscripción en Play Console: mensual/anual, precios por país, pruebas gratis si aplican y beneficios visibles.
- Los precios Pro, países iniciales, prueba gratis y descuentos deben quedar como decisión comercial pendiente hasta estimar costos reales de infraestructura, almacenamiento, soporte y operación.
- Implementar ciclo completo de suscripción: `active`, `canceled`, `grace period`, `on hold`, `paused`, `expired` y `revoked`.
- Verificar compras en backend; no confiar solo en estado local del dispositivo.
- Integrar Real-time Developer Notifications para cambios de suscripción.
- Soportar restauración de compras, compras pendientes, reconocimiento de compras, reembolsos, cancelación y enlace para administrar/cancelar en Google Play.
- Proteger beneficios Pro contra manipulación local.
- Definir qué pasa con datos Pro en compra reembolsada, revocada, vencida o en `on hold`.
- Permitir eliminación inmediata solicitada por el usuario aunque exista el año de gracia por suscripción vencida.
- Precisar la exportación durante el año de gracia: periodo disponible, reintentos si falla y aviso antes de eliminación definitiva.
- Definir qué ocurre con los 3 dispositivos Pro al bajar a Cuenta.

### 16.5 Bloqueadores antes de empresa / web admin

- Definir stack, hosting, base de datos, backups, monitoreo y estrategia de incidentes.
- Definir aislamiento multi-tenant verificable: empresa, sucursal, roles, soporte interno, auditoría y borrado por tenant.
- Definir acceso de soporte Ticko a datos de empresas: quién, cuándo, con qué registro y bajo qué permiso.
- Definir pruebas de autorización para impedir acceso cruzado entre empresas.
- Preparar ambiente demo estable para revisión o ventas: empresa de prueba, sucursal, empleados, catálogo y tickets.

## 17. Riesgos y preguntas abiertas

- Confirmar proveedor de autenticación para Cuenta/Pro.
- Diseñar la arquitectura detallada de Django REST Framework + PostgreSQL para Pro y empresa.
- Definir proveedor de pagos/Play Console para **Google Play Billing** y precios finales por país.
- Definir precio mensual/anual Pro cuando existan costos estimados de backend, almacenamiento y operación.
- Definir política legal/fiscal para retención de tickets por país si el producto escala fuera de un uso operativo simple.
- Definir si Pro tendrá reportes adicionales más allá de ventas por día/producto/método de pago.
- Detallar qué campos exactos puede guardar una configuración de plantilla Pro: logo, encabezado, pie, productos preconfigurados, textos y opciones visibles.
- Definir proyecto, stack y hosting para web admin empresarial cuando V3 sea aprobado.

## 18. Fuentes usadas

- `openspec/changes/generic-business-free-modes/exploration.md`
- Engram: `sdd/generic-business-free-modes/explore`
- Engram: `sdd/generic-business-free-modes/product-vision`
- Engram: `sdd/generic-business-free-modes/product-decisions`
- Engram: `sdd/generic-business-free-modes/planning-constraints`
- Decisiones cerradas después de Judgment Day para Ticko.
- Revisión externa enfocada en preparación de Google Play, validada parcialmente contra documentación oficial Android/Google Play.
