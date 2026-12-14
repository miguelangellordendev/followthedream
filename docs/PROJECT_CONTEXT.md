# Contexto y decisiones del proyecto

Este documento es la fuente de referencia rápida de `followthedream`. Su objetivo es conservar el conocimiento funcional y técnico del proyecto para retomar el desarrollo sin tener que reconstruir las decisiones leyendo todo el código o el historial de conversaciones.

**Regla de mantenimiento:** toda PR que cambie arquitectura, modelo de datos, comportamiento funcional, dependencias importantes o una decisión existente debe actualizar este documento. Añadir una entrada al registro de cambios y modificar la sección correspondiente. Si una decisión se sustituye, marcar la anterior como reemplazada en lugar de borrarla.

## 1. Visión general

- Aplicación móvil desarrollada con Flutter y Dart.
- Funcionalidad en desarrollo: gestión de una despensa doméstica.
- Integración futura prevista: Open Food Facts para consultar productos mediante código de barras.
- Repositorio: [miguelangellordendev/followthedream](https://github.com/miguelangellordendev/followthedream).
- Rama principal: `main`.

## 2. Stack y herramientas

- Flutter / Dart.
- Riverpod para estado y dependencias.
- Drift sobre SQLite para persistencia local.
- UUID para identificadores.
- `flutter_test`, `drift_dev` y `build_runner` para pruebas y generación de código.

Las versiones concretas se mantienen en `pubspec.yaml`; no duplicarlas aquí salvo que una versión sea una decisión relevante.

## 3. Arquitectura

Se organiza el código por funcionalidad y capas:

- `lib/core/`: infraestructura compartida, como base de datos.
- `lib/features/<feature>/domain/`: entidades y contratos/repositorios.
- `lib/features/<feature>/data/`: implementaciones y acceso a datos.
- `lib/features/<feature>/presentation/`: pantallas, providers y widgets.
- `lib/main.dart`: punto de entrada.

La capa de presentación consume providers; los providers trabajan contra contratos de dominio; las implementaciones de datos encapsulan Drift. Evitar que las pantallas accedan directamente a la base de datos.

## 4. Modelo de datos y decisiones

### Producto y entrada de despensa son conceptos distintos

- `Productos` es el catálogo de productos identificables.
- `DespensaItems` representa cada entrada concreta que el usuario añade a su despensa.
- Cada `DespensaItem` referencia un `Producto` mediante `productoId`.
- Varias entradas de despensa pueden apuntar al mismo producto. Por ejemplo, añadir dos veces leche crea dos entradas independientes, no dos fichas de catálogo.
- Eliminar una entrada elimina solo el registro de `DespensaItems`; no elimina el producto del catálogo ni otras entradas que lo referencien.

### Identidad de producto

Orden de identificación acordado:

1. Si el producto tiene código de barras, el código (`offBarcode`) es su identificador funcional. Se reutiliza el producto de catálogo que tenga ese mismo código.
2. Si no tiene código de barras, se busca entre productos manuales (sin `offBarcode`) por nombre normalizado: quitar espacios al principio/final, reducir secuencias de espacios a uno y comparar sin distinguir mayúsculas/minúsculas.
3. Si no hay coincidencia, se crea una ficha nueva de producto.
4. En todos los casos, añadir a despensa crea un nuevo `DespensaItem` con su propio ID.

La normalización actual no elimina tildes ni distingue marcas, tamaños o variantes. Por tanto, dos productos manuales con el mismo nombre normalizado se consideran el mismo producto. Si la app necesita distinguir variantes, habrá que ampliar explícitamente la identidad (por ejemplo, marca, formato o atributos) y documentar la decisión.

Un producto con código de barras y uno manual con el mismo nombre no se fusionan automáticamente: el código de barras tiene su propio espacio de identidad.

### Persistencia

- La base local se define en `lib/core/database/app_database.dart`.
- La versión actual del esquema es `2`.
- La relación entre entrada y producto es una referencia de clave foránea.
- La operación de alta resuelve/reutiliza el producto y crea la entrada dentro de una transacción.

### Migraciones de base de datos

Una migración solo es necesaria cuando cambia el esquema físico de SQLite (por ejemplo, añadir una columna, tabla, índice o cambiar una relación) y hay instalaciones que deben conservar los datos existentes. En ese caso se incrementa `schemaVersion` y se define la migración Drift correspondiente.

Cambiar únicamente la lógica de consulta/alta, sin alterar tablas ni columnas, no requiere migración. La funcionalidad de reutilización de productos descrita en esta versión no cambia el esquema.

## 5. Estado funcional conocido

- La despensa se persiste localmente y los datos sobreviven al cierre y reapertura de la aplicación en Android.
- Se pueden añadir varias entradas con el mismo producto.
- La implementación de eliminación conserva el producto de catálogo.
- La reutilización de fichas de producto se realiza al añadir, según las reglas de identidad de la sección 4.
- Las entradas duplicadas de catálogo que pudieran existir de pruebas o versiones anteriores no se fusionan automáticamente. Esta PR no realiza limpieza destructiva de datos existentes.

## 6. Pruebas

Las pruebas automatizadas existentes deben cubrir como mínimo:

- Reutilización de producto manual por nombre normalizado.
- Reutilización de producto por código de barras.
- Separación de códigos de barras distintos.
- Eliminación de una entrada sin eliminar el producto ni otras entradas.
- Persistencia de pendientes en SQLite y prevención de duplicados por nombre, ignorando mayúsculas/minúsculas.
- Transición de un pendiente a una entrada de despensa al marcarlo como comprado.

La PR #6 añade las dos últimas pruebas en `test/features/lista/presentation/lista_providers_test.dart`. La carga de datos demo y la migración de esquema todavía no tienen pruebas específicas.

Ejecutar desde la raíz:

```bash
flutter test
flutter analyze
```

## 7. Convenciones de trabajo

- Trabajar en ramas de funcionalidad; no desarrollar directamente sobre `main`.
- Mantener la separación domain/data/presentation.
- Mantener las escrituras relacionadas en transacciones.
- No borrar fichas de catálogo al eliminar entradas de despensa.
- Añadir o adaptar pruebas cuando cambie el comportamiento de un repositorio.
- Actualizar este documento en la misma PR que introduce una decisión o cambio relevante.
- No afirmar que una comprobación se ha ejecutado si no se ha ejecutado realmente.

## 8. Registro de decisiones y cambios

### 2026-12-14 — Catálogo de productos compartidos

- Se formaliza la separación entre la ficha de catálogo (`Producto`) y cada entrada de despensa (`DespensaItem`).
- Se acuerda reutilizar fichas por código de barras cuando exista y, para productos manuales, por nombre normalizado.
- Se mantiene la eliminación limitada a la entrada de despensa.
- No se fusionan automáticamente registros duplicados preexistentes.
- No se modifica el esquema SQLite; por tanto, se mantiene `schemaVersion = 1`.
- Se añaden pruebas del comportamiento de reutilización y eliminación.


## 9. Lista de la compra y despensa

- La aplicación abre inicialmente la pantalla «Lista de la compra».
- La navegación inferior tiene tres pestañas: «Compra», «Despensa» y «Añadir».
- En «Compra» se pueden añadir manualmente productos a «Pendientes» mediante el campo «¿Qué necesitas?».
- Cada pendiente tiene una casilla para marcarlo como comprado; al hacerlo pasa automáticamente a la despensa.
- «Despensa» muestra las entradas compradas y su fecha («Comprado hoy», «Comprado ayer» o fecha breve; se añade el año cuando la compra pertenece a otro año).
- Desde la despensa se pueden eliminar entradas; desde pendientes se pueden eliminar productos.
- En «Añadir», la opción manual vuelve a la lista de la compra. Escanear código de barras, fotografiar producto y escanear ticket se muestran como «Próximamente».
- Los datos de lista y despensa se guardan localmente y están disponibles sin conexión. No hay cuentas ni sincronización entre dispositivos.
- En modo debug se insertan datos de demostración únicamente si la despensa y la lista están vacías; las compilaciones de producción no los cargan.

### Persistencia de pendientes y fecha de compra

- Los pendientes se guardan como texto en la tabla auxiliar SQLite `lista_pendientes` (`id`, `nombre`, `created_at`). No crean una ficha de catálogo hasta que se marcan como comprados.
- Al marcar un pendiente como comprado, se crea una entrada en `DespensaItems` y se elimina de `lista_pendientes`.
- Se reutiliza `DespensaItems.createdAt` como fecha de compra; no se añade una columna nueva para ella.
- Se evita añadir dos pendientes con el mismo nombre, ignorando mayúsculas/minúsculas. Se permiten entradas repetidas en la despensa.
- La tabla auxiliar se crea mediante SQL administrado por la estrategia de migración de Drift. El esquema versionado pasa a `2`; las instalaciones con versión `1` crean la tabla al actualizar. Los datos existentes de despensa se conservan.

### 2026-12-14 — PR #6: lista de la compra, despensa y datos de desarrollo

- Se incorpora la navegación «Compra», «Despensa» y «Añadir», con la lista de pendientes persistente y su transición automática a la despensa al marcar un producto como comprado.
- Se amplía SQLite a schema version 2 para crear la tabla auxiliar `lista_pendientes`; las instalaciones existentes conservan sus datos.
- La despensa muestra la fecha de compra. Usa «Comprado hoy» y «Comprado ayer» cuando corresponde; para otras fechas muestra día y mes, añadiendo el año si es distinto del actual.
- Compra y Despensa usan tarjetas individuales, estados vacíos con sus textos e iconos, y cabeceras sin subtítulos. La pestaña Despensa usa `Icons.kitchen_outlined` / `Icons.kitchen`.
- Marcar como comprado incluye animación de check y confirmación; los duplicados muestran un aviso. La eliminación de entradas recupera la animación de colapso.
- «Añadir» ofrece alta manual y accesos informativos «Próximamente», con descripciones completas y espaciado uniforme.
- En modo debug se insertan datos de demostración de distintas fechas (incluidos 2025 y el cambio 2025/2026) y varios pendientes, solo si ambas listas están vacías. En release no se cargan.
- Los cambios visuales y los datos de demostración no requieren cambios adicionales al esquema de la PR; no se han ejecutado `flutter test` ni `flutter analyze` desde el entorno remoto.
