# Ticket App

App móvil Android en Flutter para crear, guardar, exportar e imprimir tickets térmicos de 57/58mm, totalmente offline.

## MVP implementado

- CRUD base de tickets (crear, guardar local, listar historial, ver detalle, reimprimir).
- Ajustes persistentes del negocio (snapshot en cada ticket).
- Exportación de todos los tickets a un único PDF ordenado por fecha (más reciente primero).
- Impresión por Bluetooth ESC/POS para impresoras 57/58mm usando dispositivos emparejados.

## Arquitectura

Capas usadas:

- `lib/domain`: modelos y contratos de repositorio.
- `lib/data`: implementación de persistencia local con Hive.
- `lib/application`: estado con Riverpod (controllers/providers).
- `lib/presentation`: UI (Home/Historial, Nuevo Ticket, Ajustes).
- `lib/services`: formateo de ticket, exportación PDF e impresión Bluetooth.

## Decisiones técnicas

- Persistencia: **Hive**
	- Elegido por simplicidad, rendimiento local y baja fricción para un MVP offline de una sola app/dispositivo.
	- Evita complejidad de migraciones SQL en esta primera versión.
- Estado: **Riverpod**
	- Escalable, explícito y consistente para desacoplar UI de lógica de negocio.

## Dependencias principales

- `hive`, `hive_flutter`
- `flutter_riverpod`
- `pdf`, `printing`
- `print_bluetooth_thermal`, `esc_pos_utils_plus`
- `permission_handler`
- `intl`, `path_provider`

## Ejecutar proyecto

1. Instalar Flutter SDK y Android toolchain.
2. En la raíz del proyecto ejecutar:

```bash
flutter pub get
flutter run
```

## Uso rápido

1. Ir a **Ajustes** y configurar datos del negocio.
2. Volver a **Home** y crear **Nuevo Ticket**.
3. Guardar o **Guardar e Imprimir**.
4. Desde Home usar **Exportar todo a PDF** para generar/compartir un PDF único.
5. Usar **Seleccionar impresora** para elegir una Bluetooth emparejada y conectar.

## Permisos Bluetooth Android 12+

La app incluye en `AndroidManifest.xml`:

- `BLUETOOTH_CONNECT`
- `BLUETOOTH_SCAN`

Y para Android <= 11:

- `BLUETOOTH`
- `BLUETOOTH_ADMIN`
- `ACCESS_FINE_LOCATION`

Además, en runtime se solicitan permisos con `permission_handler` antes de listar/conectar impresoras.

## Notas

- El formateo está optimizado a ancho térmico 57/58mm (columnas, totales alineados a la derecha, separadores).
- El logo está omitido en esta versión (solo texto), según el alcance MVP.
