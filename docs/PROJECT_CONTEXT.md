# Contexto y decisiones del proyecto

Este documento es la referencia funcional y técnica de FollowTheDream. Toda PR que cambie arquitectura, modelo de datos, comportamiento o decisiones relevantes debe actualizar la sección correspondiente y el registro de cambios.

## 1. Visión general

- Aplicación móvil desarrollada con Flutter y Dart.
- MVP centrado en la lista de la compra y la gestión de una despensa doméstica.
- Integración con Open Food Facts: búsqueda y consulta de productos, con incorporación local explícita a Compra o Despensa.
- Repositorio: [miguelangellordendev/followthedream](https://github.com/miguelangellordendev/followthedream).
- Rama principal: `main`.

La persistencia actual es local por dispositivo, mediante SQLite/Drift. La aplicación funciona sin conexión; todavía no hay cuentas, sincronización ni migración de datos entre dispositivos.

## 2. Stack y herramientas

- Flutter / Dart.
- Riverpod para estado y dependencias.
- Drift sobre SQLite para persistencia local.
- UUID para identificadores.
- `http` para las consultas HTTP de Open Food Facts.
- `drift_dev` y `build_runner` para generar el código de Drift.
- `flutter_test` para pruebas automatizadas.

Las versiones concretas se mantienen en `pubspec.yaml`.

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

- `Productos` es el catálogo de productos identificables.
- `DespensaItems` representa cada entrada concreta que el usuario añade a su despensa e incluye el origen de esa incorporación.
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

- `ListaPendientes` es una tabla Drift con `id`, `nombre`, `nombreNormalizado`, `offBarcode` opcional, `origen` y `createdAt` tipado como `DateTime`. `nombreNormalizado` almacena el nombre recortado, con espacios compactados y en minúsculas. Los duplicados manuales se controlan por nombre normalizado y los productos OFF por código de barras, mediante índices únicos parciales separados.
- `ListaRepositorio` define el contrato de dominio y `ListaDriftRepositorio` encapsula las consultas y escrituras Drift.
- Los pendientes no crean una ficha de catálogo hasta que se marcan como comprados.
- Los pendientes manuales no permiten duplicados por nombre normalizado. Los pendientes procedentes de OFF no permiten duplicados por código de barras; dos productos OFF distintos pueden compartir nombre sin confundirse.
- Al marcar un pendiente como comprado, la creación/reutilización del producto, la inserción en despensa y el borrado del pendiente se ejecutan dentro de una única transacción SQLite. Si el pendiente procede de OFF, conserva su `offBarcode` al pasar a despensa.
- La fecha de compra se guarda en `DespensaItems.createdAt`; no se añade una columna separada.
- `origen` registra la vía de incorporación en cada pendiente o entrada de despensa, sin asociarla a la ficha compartida de catálogo. Los valores actuales son `manual`, `open_food_facts` y `ticket`.

### Esquema SQLite durante el desarrollo

- La versión actual del esquema es `6`.
- La estrategia destructiva de `onUpgrade` es temporal y exclusiva del desarrollo local; no es válida para una app distribuida.
- `Productos`, `DespensaItems` y `ListaPendientes` están declaradas como tablas Drift.
- Los índices únicos parciales se crean tanto en instalaciones nuevas como después de un reinicio de esquema.
- No mantenemos migraciones históricas ni compatibilidad entre versiones durante esta fase del MVP: cuando cambia `schemaVersion`, `onUpgrade` elimina las tablas locales y las vuelve a crear con el esquema actual.
- Esto implica perder los datos locales al actualizar una instalación cuyo esquema sea anterior. Es intencionado y aceptable mientras la aplicación está en desarrollo y no hay datos de usuarios que debamos conservar.
- Antes de distribuir la aplicación a otras personas (incluida una beta externa o una release pública), hay que sustituir este reinicio destructivo por migraciones reales que preserven los datos. No se debe publicar una versión con este `onUpgrade`.
- Las instalaciones nuevas crean las tres tablas mediante `createAll()`.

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
- Las consultas a OFF siguen siendo de solo lectura. Cuando el usuario decide añadir un producto desde su detalle, se guarda localmente en Compra o Despensa y se marca su origen como `open_food_facts`. No se incorpora cámara, escáner de producto ni lectura de tickets; el origen `ticket` queda preparado para una futura integración.
- Compra, Despensa y Añadir permiten desplazamiento vertical cuando el contenido no cabe.
- La interfaz usa tarjetas individuales, estados vacíos, animaciones y avisos de duplicado.
- Los datos son locales a cada dispositivo. No hay cuentas ni sincronización.

## 6. Pruebas y validación

La PR de la lista añadió pruebas para persistencia/deduplicación de pendientes y transición a despensa. La integración OFF añade pruebas unitarias con `http/testing.dart` y `MockClient`, sin red real, para parseo, campos opcionales nulos, error de red, búsqueda sin resultados y producto sin datos. La ejecución local de estas pruebas y de `flutter analyze` debe confirmarse antes de integrar.

Siguen pendientes pruebas específicas para:
- Atomicidad de la transición de pendiente a despensa.
- Carga de datos demo y condición de base vacía.

No mantenemos pruebas de migraciones históricas: durante el desarrollo, una actualización de esquema reinicia la base de datos local intencionadamente.

Ejecutar desde la raíz del proyecto:

```bash
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter analyze
```

El primer comando regenera `lib/core/database/app_database.g.dart` tras modificar las tablas Drift. No se debe editar manualmente ese archivo generado. No afirmar que los comandos se han ejecutado si no se han ejecutado realmente.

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

- Se incrementa el esquema de versión 3 a 4 (la versión 3 ya corresponde a la refactorización Drift de la PR #7).
- La migración reconstruye `lista_pendientes` sin descartar registros, añade `offBarcode` nullable y reemplaza la unicidad global de nombre por índices únicos parciales: barcode para productos OFF y nombre normalizado para pendientes manuales.
- Se añade un índice único parcial sobre `productos.offBarcode`; los valores nulos de productos manuales pueden repetirse. Si existen códigos duplicados no nulos, la creación del índice falla explícitamente y la migración se revierte, sin borrar datos.
- `ListaPendiente` incorpora `offBarcode`. Los contratos de lista y despensa aceptan `ProductoOff`.
- Añadir a Compra comprueba duplicados por barcode cuando está disponible y por nombre normalizado solo para pendientes manuales. Si OFF no devuelve nombre, se usa «Producto sin nombre (barcode)».
- Añadir directamente a Despensa reutiliza la ficha por barcode o crea una nueva, y siempre crea una entrada de cantidad `1 ud`.
- Al marcar como comprado un pendiente OFF, se conserva el barcode en la ficha de producto. Las operaciones de escritura se realizan en transacciones.
- El detalle OFF incorpora «Añadir a la lista» y «Añadir a la despensa», con confirmación mediante snackbar. La lista y la despensa actualizan su estado Riverpod al completar la operación.
- Se añaden pruebas de repositorio para deduplicación por barcode/nombre, conservación del barcode al marcar como comprado y reutilización de ficha con nuevas entradas de despensa.
- Regenerar el código de Drift después de modificar las tablas: `dart run build_runner build --delete-conflicting-outputs`.
- La migración conserva los pendientes existentes y los datos de productos/despensa. No se elimina información del usuario.


### 2026-12-15 — Origen de incorporación de productos

- Se añade el enum compartido `OrigenProducto` con los valores `manual`, `open_food_facts` y `ticket`.
- El origen se guarda en cada `ListaPendiente` y cada `DespensaItem`, no en la ficha `Producto`, para conservar la procedencia de cada alta aunque se reutilice el mismo producto del catálogo.
- La transición de Compra a Despensa conserva el origen original.
- Las tarjetas de Compra y Despensa muestran una etiqueta compacta y compartida: «Manual», «Open Food Facts» o «Ticket».
- Se incrementa el esquema de Drift de 4 a 5. La migración añade las columnas con valor predeterminado `manual`, sin modificar ni eliminar los registros existentes.
- El origen `ticket` queda modelado y visible, pero la lectura/importación de tickets no forma parte de esta entrega.


### Ajuste final de esquema en PR #9

- La versión final del esquema de esta PR es `6`. Durante el desarrollo se abandonó la migración incremental y se adoptó un reinicio completo de las tablas `despensa_items`, `lista_pendientes` y `productos` cuando `schemaVersion` cambia.
- Este comportamiento elimina todos los datos locales de instalaciones con un esquema anterior. Se acepta únicamente mientras la app se desarrolla y prueba en dispositivos propios.
- **Bloqueo previo a distribución:** antes de entregar una beta a otras personas o publicar la app, hay que implementar y probar migraciones reales que conserven los datos. No distribuir ninguna versión que mantenga este `onUpgrade` destructivo.
- La lista de la compra muestra primero los productos añadidos más recientemente. El repositorio persiste explícitamente `createdAt` y consulta en orden descendente.
