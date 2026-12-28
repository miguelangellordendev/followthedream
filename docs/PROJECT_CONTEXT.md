# Contexto y decisiones del proyecto

Este documento es la referencia funcional y técnica de FollowTheDream. Toda PR que cambie arquitectura, modelo de datos, comportamiento o decisiones relevantes debe actualizar la sección correspondiente y el registro de cambios.

## 1. Visión general

- Aplicación móvil desarrollada con Flutter y Dart.
- MVP centrado en la lista de la compra y la gestión de una despensa doméstica.
- Integración con Open Food Facts: búsqueda y consulta de productos, con incorporación local a Compra o Despensa.
- Repositorio: [miguelangellordendev/followthedream](https://github.com/miguelangellordendev/followthedream).
- Rama principal: `main`.

La persistencia actual es local por dispositivo, mediante SQLite/Drift. La aplicación funciona sin conexión; todavía no hay cuentas, sincronización ni migración de datos entre dispositivos.

## 2. Stack y herramientas

- Flutter / Dart.
- Riverpod para estado y dependencias.
- Drift sobre SQLite para persistencia local.
- UUID para identificadores.
- `http` para las consultas HTTP de Open Food Facts.
- `mobile_scanner` para leer códigos de barras con la cámara en Android e iOS.
- `drift_dev` y `build_runner` para generar el código de Drift.
- `flutter_test` para pruebas automatizadas.

Las versiones concretas se mantienen en `pubspec.yaml`.

### Reintentos de providers

- La aplicación desactiva globalmente los reintentos automáticos de Riverpod mediante `noAutomaticProviderRetry`, configurado en el `ProviderScope` raíz desde `lib/main.dart`.
- La política devuelve `null` para cualquier error: cada operación falla una sola vez y la interfaz decide si ofrece un reintento explícito. Esto evita que errores esperables de consulta (por ejemplo, un producto inexistente en OFF o un timeout) disparen nuevas peticiones y mantengan al usuario esperando.
- Es una decisión global: afecta a todos los providers, no solo a Open Food Facts. Si en el futuro algún provider necesita reintentos automáticos, habrá que diseñarlos y configurarlos explícitamente de forma selectiva, revisando esta política y sus pruebas.

## 3. Arquitectura

El código se organiza por funcionalidad y capas:

- `lib/core/`: infraestructura compartida, base de datos y tema.
- `lib/features/<feature>/domain/`: entidades y contratos/repositorios.
- `lib/features/<feature>/data/`: implementaciones de repositorios y acceso a datos.
- `lib/features/<feature>/presentation/`: pantallas, providers y widgets.
- `lib/main.dart`: punto de entrada y configuración de la aplicación.

La presentación consume providers. Los providers dependen de contratos de dominio y las implementaciones de datos encapsulan Drift o las integraciones HTTP externas. Las pantallas y providers no deben ejecutar SQL ni realizar peticiones HTTP directamente.

Los colores compartidos se centralizan en `lib/core/theme/app_colors.dart` y el tema Material en `lib/core/theme/app_theme.dart`. El verde principal acordado es `#2D5016`.

## 4. Modelo de datos y persistencia

### Producto y entrada de despensa

- `Productos` es el catálogo de productos identificables y guarda nombre y código de barras opcional.
- `DespensaItems` representa cada entrada concreta que el usuario añade a su despensa e incluye el origen de incorporación.
- Cada `DespensaItem` referencia un `Producto` mediante `productoId`.
- Varias entradas pueden apuntar al mismo producto.
- Eliminar una entrada elimina solo el registro de `DespensaItems`, no la ficha de catálogo ni otras entradas.

### Identidad de producto

1. Si existe código de barras, se reutiliza el producto de catálogo con ese mismo `offBarcode`; la base de datos impide códigos repetidos mediante un índice único parcial (solo valores no nulos).
2. Si no existe código, se buscan productos manuales (sin `offBarcode`) por nombre normalizado: se recortan los extremos, se reducen secuencias de espacios y se compara sin distinguir mayúsculas/minúsculas.
3. Si no hay coincidencia, se crea una ficha nueva.
4. Cada alta en despensa crea una nueva entrada con su propio ID.

La normalización actual no elimina tildes ni distingue marcas, tamaños o variantes. Un producto con código de barras y otro manual con el mismo nombre no se fusionan automáticamente.

### Lista de la compra

- `ListaPendientes` es una tabla Drift con `id`, `nombre`, `nombreNormalizado`, `offBarcode` opcional, `origen` y `createdAt` (`DateTime`). Los pendientes manuales se deduplican por nombre normalizado y los de OFF por código de barras.
- `ListaRepositorio` define el contrato de dominio y `ListaDriftRepositorio` encapsula las consultas y escrituras Drift.
- Los pendientes no crean una ficha de catálogo hasta que se marcan como comprados.
- Los pendientes manuales no permiten duplicados por nombre normalizado. Los pendientes procedentes de OFF no permiten duplicados por código de barras; dos productos OFF distintos pueden compartir nombre sin confundirse.
- Al marcar un pendiente como comprado, la creación/reutilización del producto, la inserción en despensa y el borrado del pendiente se ejecutan dentro de una única transacción SQLite. Si el pendiente procede de OFF, conserva su `offBarcode` al pasar a despensa.
- La fecha de compra se guarda en `DespensaItems.createdAt`; no se añade una columna separada.
- `origen` registra la vía de incorporación en cada pendiente o entrada de despensa, sin asociarla a la ficha compartida de catálogo. Los valores actuales son `manual`, `open_food_facts`, `escaneado` y `ticket`.

### Esquema SQLite durante el desarrollo

- La versión actual es `6`.
- Las tres tablas (`Productos`, `DespensaItems` y `ListaPendientes`) están declaradas en Drift; los índices únicos parciales se crean al instalar y al recrear el esquema.
- Durante el desarrollo, `onUpgrade` elimina las tres tablas y las crea de nuevo. No se mantienen migraciones históricas y una actualización de esquema pierde los datos locales.
- Esta estrategia solo es válida para desarrollo local. Antes de distribuir una beta externa o una release pública, hay que implementar y probar migraciones que preserven los datos.

### Datos de demostración

- Solo se cargan en modo debug.
- Se insertan únicamente si el catálogo de productos, la despensa y los pendientes están vacíos. El catálogo también se comprueba porque las fichas de producto se conservan al eliminar entradas de despensa; así se evita volver a insertar IDs demo ya existentes.
- Incluyen productos con fechas variadas y varios pendientes para comprobar la presentación de fechas.
- No se cargan en compilaciones release.

## 5. Estado funcional y pantallas

- La aplicación abre inicialmente «Lista de la compra».
- La navegación inferior tiene tres pestañas: «Compra», «Despensa» y «Añadir».
- En «Compra» se añaden productos manualmente a «Pendientes» mediante el campo «¿Qué necesitas?». Cada tarjeta muestra una etiqueta discreta con el origen.
- Cada pendiente puede marcarse como comprado; desaparece de pendientes y aparece en despensa.
- «Despensa» muestra las entradas compradas, su fecha y una etiqueta discreta con el origen: «Manual», «Open Food Facts» o «Ticket». La fecha se presenta como «Comprado hoy», «Comprado ayer» o fecha breve; se añade el año si es distinto del actual.
- Se pueden eliminar entradas de despensa y pendientes.
- En «Añadir», la opción manual vuelve a la lista de la compra.
- «Buscar en Open Food Facts» permite buscar por texto o introducir un código de barras, consultar resultados con imagen/nombre/marca y abrir el detalle del producto.
- El detalle muestra los datos disponibles: marca, cantidad, Nutri-Score, kcal por 100 g, alérgenos e ingredientes. Los campos ausentes permanecen vacíos y se comunican los estados de carga, error, sin resultados y producto sin datos.
- La atribución de Open Food Facts, la licencia de base de datos ODbL 1.0.0 y la licencia de imágenes CC BY-SA 3.0 se muestran en las pantallas de búsqueda y detalle.
- Desde el detalle de OFF se puede añadir un producto a Compra o directamente a Despensa. Se guarda localmente y se marca su origen como `open_food_facts`.
- «Escanear código de barras» abre la cámara y valida códigos numéricos de 8 a 14 dígitos, cubriendo formatos de producto EAN/UPC habituales.
- Tras escanear, se busca primero en el catálogo local y en los pendientes. Si no existe localmente, se consulta Open Food Facts con un límite total de 10 segundos, incluida la espera entre consultas.
- Si OFF no tiene el producto o no dispone de datos (HTTP 404 incluido), se permite introducir el nombre manualmente. Si hay un error de conexión, timeout u otro fallo de consulta, se muestra una pantalla con reintento y entrada manual, sin exponer detalles HTTP. El código escaneado se guarda junto al nombre y se reutiliza en futuras búsquedas locales.
- Los productos completados manualmente tras escanear mantienen origen `escaneado`. Las fichas locales guardan por ahora únicamente nombre y código de barras; no se persisten localmente los datos nutricionales de OFF.
- Compra, Despensa y Añadir permiten desplazamiento vertical cuando el contenido no cabe.
- La interfaz usa tarjetas individuales, estados vacíos, animaciones y avisos de duplicado.
- Los datos son locales a cada dispositivo. No hay cuentas ni sincronización.

## 6. Pruebas y validación

Hay pruebas para el cliente OFF con `MockClient`, para la búsqueda local por código de barras, para verificar que Riverpod no reintenta automáticamente providers que fallan y para los repositorios de Compra y Despensa: deduplicación, conservación del barcode al marcar como comprado, reutilización de fichas y persistencia del origen, incluido `ticket`.

Siguen pendientes pruebas específicas para:
- Atomicidad de la transición de pendiente a despensa.
- Carga de datos demo y condición de base vacía.

No hay pruebas de migraciones históricas: durante el desarrollo, cambiar el esquema reinicia la base local.

Ejecutar desde la raíz del proyecto:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter analyze
```

El primer comando resuelve dependencias y actualiza `pubspec.lock`. El segundo regenera `lib/core/database/app_database.g.dart` tras modificar las tablas Drift. No se debe editar manualmente ese archivo generado.

## 7. Convenciones de trabajo

- Trabajar en ramas de funcionalidad/refactorización; no desarrollar directamente sobre `main`.
- Mantener la separación domain/data/presentation.
- Mantener escrituras relacionadas en transacciones.
- No borrar fichas de catálogo al eliminar entradas de despensa.
- Añadir o adaptar pruebas cuando cambie el comportamiento de un repositorio, salvo que el alcance de una tarea indique expresamente lo contrario.
- Actualizar este documento en la misma PR que introduce una decisión o cambio relevante.

## 8. Registro de decisiones y cambios

### 2026-12-14 — Catálogo de productos compartidos

- Se formaliza la separación entre la ficha de catálogo (`Producto`) y cada entrada de despensa (`DespensaItem`).
- Se acuerda reutilizar fichas por código de barras cuando exista y, para productos manuales, por nombre normalizado.
- Se mantiene la eliminación limitada a la entrada de despensa.
- No se fusionan automáticamente registros duplicados preexistentes.
- Esta funcionalidad no modificó el esquema de base de datos en aquella versión.

### 2026-12-14 — PR #6: lista de la compra y transición a despensa

- Se incorpora la navegación «Compra», «Despensa» y «Añadir», con pendientes persistentes y transición automática a despensa.
- La versión 2 introdujo la tabla auxiliar `lista_pendientes`; las instalaciones existentes conservaban los datos de despensa.
- Se muestra la fecha de compra en las entradas de despensa.
- Se incorporan estados vacíos, tarjetas, animaciones, avisos de duplicado y datos demo solo en debug.
- La pestaña Despensa usa `Icons.kitchen_outlined` / `Icons.kitchen`.
- No se ejecutaron `flutter test` ni `flutter analyze` desde el entorno remoto.

### 2026-12-15 — PR #8: integración inicial Open Food Facts

- Se incorpora `ProductoOff` y el contrato `ProductoOffRepositorio` en domain, junto con errores tipados para conexión, timeout, ausencia de resultados, producto sin datos y errores de API.
- `ProductoOffHttpRepositorio` implementa las consultas con `http`, inyecta el cliente para pruebas y limita la respuesta mediante `fields`.
- Para búsqueda de texto se usa Search-a-licious (`POST https://search.openfoodfacts.org/search`), ya que la documentación oficial indica que la búsqueda libre no está disponible en la API v2/v3 clásica y que el endpoint de texto antiguo es legacy.
- Para consultar por código de barras se usa la API de productos v3.6 (`GET https://world.openfoodfacts.org/api/v3.6/product/{barcode}`).
- Se configura un User-Agent identificativo. El correo está aislado en la constante `userAgent` y debe sustituirse por el correo real de contacto antes de publicar la app.
- Se añade el permiso `android.permission.INTERNET` al manifiesto principal de Android para que las consultas también funcionen en compilaciones release (debug/profile ya lo declaraban).
- La búsqueda requiere al menos 3 caracteres, aplica debounce en presentación y un intervalo mínimo de 6 segundos entre búsquedas; las consultas de producto se espacian 4 segundos y se cachean en memoria durante la sesión. No se implementan descargas masivas ni reintentos automáticos.
- La pestaña Añadir incorpora «Buscar en Open Food Facts» y pantallas de resultados/detalle. La atribución OFF, ODbL 1.0.0 y CC BY-SA 3.0 para imágenes es visible en búsqueda y detalle.
- Se añaden tests con `MockClient` para parseo, campos opcionales nulos, producto sin datos, fallo de red y búsqueda vacía; no realizan llamadas reales a OFF. La ejecución de tests y analyzer queda pendiente de validación local.
- Se extraen el widget `AtribucionOff` a `presentation/widgets/atribucion_off.dart` y el patrón `productoOffCodigoBarrasPattern` a `domain/constants/producto_off_constants.dart`, reutilizándolos desde ambas pantallas y desde provider/repositorio para evitar duplicaciones.
- No se guardan productos consultados en SQLite, no se modifica el esquema y no se añade cámara ni escáner.

### 2026-12-15 — PR #7: refactorización de repositorio, Drift y tema

- Se añade `ListaRepositorio` en domain y `ListaDriftRepositorio` en data; el provider deja de acceder directamente a Drift.
- `ListaPendientes` pasa a formar parte del esquema tipado de Drift. La fecha de creación pasa a ser `DateTime`.
- Se incrementa `schemaVersion` a 3. En aquella iteración se recreó únicamente la tabla auxiliar de pendientes; posteriormente se adoptó el reinicio completo de la base de datos para cambios de esquema durante el desarrollo.
- La transición de pendiente a despensa se ejecuta en una única transacción.
- La inserción de pendientes comprueba la clave normalizada dentro de una transacción y la tabla aplica una restricción única sobre esa clave.
- Se centralizan colores y tema en `lib/core/theme`, recuperando `#2D5016` como verde principal.
- Se corrigen las colisiones entre entidades de dominio y clases generadas por Drift ocultando `Producto`, `DespensaItem` y `ListaPendiente` en el import de `app_database.dart` del repositorio de lista.
- Se añaden claves estables `ValueKey(item.id)` a los elementos animados de Compra y Despensa para que Flutter mantenga la identidad de cada tarjeta al eliminar otra y pueda animar correctamente el desplazamiento de las restantes.
- El usuario ejecutó `dart run build_runner build --delete-conflicting-outputs` y confirmó que `flutter analyze` termina sin errores.
- El usuario probó la app en el emulador Android y dio por correcta la animación de eliminación. Se observó una desconexión de Flutter con el dispositivo (`Lost connection to device`) al dejar de estar visible/cerrar la app, sin errores de aplicación asociados en el log compartido.
- No se implementan tests nuevos en esta PR, según el alcance acordado; no consta una ejecución de `flutter test` para esta PR.


### 2026-12-15 — PR #9: añadir productos OFF a Compra y Despensa

- El detalle de OFF permite añadir el producto a la lista de la compra o directamente a la despensa.
- En Compra se deduplica por barcode para productos OFF y por nombre normalizado para productos manuales. En Despensa se reutiliza la ficha de catálogo cuando corresponde, pero cada alta crea una entrada nueva.
- `OrigenProducto` registra `manual`, `open_food_facts` o `ticket` en cada pendiente y entrada de despensa. El origen se conserva al pasar de Compra a Despensa.
- La lista muestra primero los productos añadidos más recientemente.
- El esquema final es la versión `6`. Durante el desarrollo, `onUpgrade` reinicia las tres tablas; antes de distribuir la app hay que sustituirlo por migraciones probadas que preserven los datos.
- Se añaden pruebas para deduplicación, conservación del barcode, reutilización de fichas y persistencia del origen.



### 2026-12-15 — PR #10: escáner de códigos de barras

- Se integra `mobile_scanner` para leer códigos de barras desde la cámara en Android e iOS.
- El flujo consulta primero el catálogo y los pendientes locales; si no encuentra el código, consulta Open Food Facts.
- Si OFF no devuelve producto o no tiene datos, se puede crear una ficha con nombre y código de barras y añadirla a Compra o Despensa.
- Los productos creados desde el escáner se identifican con el origen `escaneado`; el código queda guardado para reconocer el producto en futuros escaneos.
- La consulta de producto OFF tiene un límite total de 10 segundos, incluida la espera de intervalo. Los errores HTTP técnicos no se muestran al usuario.
- Se desactivan globalmente los reintentos automáticos de Riverpod en `ProviderScope` mediante `noAutomaticProviderRetry`, centralizado en `lib/core/providers/provider_retry.dart`. La decisión afecta a todos los providers; los reintentos quedan bajo control explícito de la interfaz (botón «Reintentar»). Se añade una prueba que verifica que un provider que lanza una excepción solo se ejecuta una vez.
- No se modifica el esquema SQLite: se reutilizan el nombre, `offBarcode` y los campos de origen existentes.


### 2026-12-28 — Escaneo de tickets con OCR

- Se incorpora fotografía de tickets y reconocimiento de texto en el dispositivo mediante Google ML Kit; las imágenes no se envían a ningún servidor.
- El parser filtra líneas habituales de totales, impuestos y medios de pago y elimina precios al final de las líneas. La extracción es heurística: el usuario revisa y corrige los nombres antes de incorporarlos.
- La pantalla permite desmarcar líneas y elegir si los productos se añaden a Compra o directamente a Despensa.
- Los productos incorporados desde ticket conservan el origen ticket en cada pendiente o entrada de despensa. No se modifica el esquema SQLite.
- Se añaden image_picker y las descripciones de permisos de cámara/fotos para iOS.
- La resolución de dependencias y la ejecución de flutter test y flutter analyze quedan pendientes de validación local.
