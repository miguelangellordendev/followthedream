// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProductosTable extends Productos
    with TableInfo<$ProductosTable, Producto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offBarcodeMeta = const VerificationMeta(
    'offBarcode',
  );
  @override
  late final GeneratedColumn<String> offBarcode = GeneratedColumn<String>(
    'off_barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, offBarcode, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Producto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('off_barcode')) {
      context.handle(
        _offBarcodeMeta,
        offBarcode.isAcceptableOrUnknown(data['off_barcode']!, _offBarcodeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Producto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Producto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      offBarcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}off_barcode'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProductosTable createAlias(String alias) {
    return $ProductosTable(attachedDatabase, alias);
  }
}

class Producto extends DataClass implements Insertable<Producto> {
  final String id;
  final String nombre;
  final String? offBarcode;
  final DateTime createdAt;
  const Producto({
    required this.id,
    required this.nombre,
    this.offBarcode,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || offBarcode != null) {
      map['off_barcode'] = Variable<String>(offBarcode);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProductosCompanion toCompanion(bool nullToAbsent) {
    return ProductosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      offBarcode: offBarcode == null && nullToAbsent
          ? const Value.absent()
          : Value(offBarcode),
      createdAt: Value(createdAt),
    );
  }

  factory Producto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Producto(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      offBarcode: serializer.fromJson<String?>(json['offBarcode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'offBarcode': serializer.toJson<String?>(offBarcode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Producto copyWith({
    String? id,
    String? nombre,
    Value<String?> offBarcode = const Value.absent(),
    DateTime? createdAt,
  }) => Producto(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    offBarcode: offBarcode.present ? offBarcode.value : this.offBarcode,
    createdAt: createdAt ?? this.createdAt,
  );
  Producto copyWithCompanion(ProductosCompanion data) {
    return Producto(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      offBarcode: data.offBarcode.present
          ? data.offBarcode.value
          : this.offBarcode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Producto(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('offBarcode: $offBarcode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, offBarcode, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Producto &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.offBarcode == this.offBarcode &&
          other.createdAt == this.createdAt);
}

class ProductosCompanion extends UpdateCompanion<Producto> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<String?> offBarcode;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ProductosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.offBarcode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductosCompanion.insert({
    required String id,
    required String nombre,
    this.offBarcode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre);
  static Insertable<Producto> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? offBarcode,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (offBarcode != null) 'off_barcode': offBarcode,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductosCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<String?>? offBarcode,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ProductosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      offBarcode: offBarcode ?? this.offBarcode,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (offBarcode.present) {
      map['off_barcode'] = Variable<String>(offBarcode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('offBarcode: $offBarcode, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DespensaItemsTable extends DespensaItems
    with TableInfo<$DespensaItemsTable, DespensaItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DespensaItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES productos (id)',
    ),
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  @override
  late final GeneratedColumn<double> cantidad = GeneratedColumn<double>(
    'cantidad',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _unidadMeta = const VerificationMeta('unidad');
  @override
  late final GeneratedColumn<String> unidad = GeneratedColumn<String>(
    'unidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ud'),
  );
  static const VerificationMeta _caducaElMeta = const VerificationMeta(
    'caducaEl',
  );
  @override
  late final GeneratedColumn<DateTime> caducaEl = GeneratedColumn<DateTime>(
    'caduca_el',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _origenMeta = const VerificationMeta('origen');
  @override
  late final GeneratedColumn<String> origen = GeneratedColumn<String>(
    'origen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productoId,
    cantidad,
    unidad,
    caducaEl,
    createdAt,
    origen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'despensa_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<DespensaItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    }
    if (data.containsKey('unidad')) {
      context.handle(
        _unidadMeta,
        unidad.isAcceptableOrUnknown(data['unidad']!, _unidadMeta),
      );
    }
    if (data.containsKey('caduca_el')) {
      context.handle(
        _caducaElMeta,
        caducaEl.isAcceptableOrUnknown(data['caduca_el']!, _caducaElMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('origen')) {
      context.handle(
        _origenMeta,
        origen.isAcceptableOrUnknown(data['origen']!, _origenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DespensaItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DespensaItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cantidad'],
      )!,
      unidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unidad'],
      )!,
      caducaEl: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}caduca_el'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      origen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origen'],
      )!,
    );
  }

  @override
  $DespensaItemsTable createAlias(String alias) {
    return $DespensaItemsTable(attachedDatabase, alias);
  }
}

class DespensaItem extends DataClass implements Insertable<DespensaItem> {
  final String id;
  final String productoId;
  final double cantidad;
  final String unidad;
  final DateTime? caducaEl;
  final DateTime createdAt;
  final String origen;
  const DespensaItem({
    required this.id,
    required this.productoId,
    required this.cantidad,
    required this.unidad,
    this.caducaEl,
    required this.createdAt,
    required this.origen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['producto_id'] = Variable<String>(productoId);
    map['cantidad'] = Variable<double>(cantidad);
    map['unidad'] = Variable<String>(unidad);
    if (!nullToAbsent || caducaEl != null) {
      map['caduca_el'] = Variable<DateTime>(caducaEl);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['origen'] = Variable<String>(origen);
    return map;
  }

  DespensaItemsCompanion toCompanion(bool nullToAbsent) {
    return DespensaItemsCompanion(
      id: Value(id),
      productoId: Value(productoId),
      cantidad: Value(cantidad),
      unidad: Value(unidad),
      caducaEl: caducaEl == null && nullToAbsent
          ? const Value.absent()
          : Value(caducaEl),
      createdAt: Value(createdAt),
      origen: Value(origen),
    );
  }

  factory DespensaItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DespensaItem(
      id: serializer.fromJson<String>(json['id']),
      productoId: serializer.fromJson<String>(json['productoId']),
      cantidad: serializer.fromJson<double>(json['cantidad']),
      unidad: serializer.fromJson<String>(json['unidad']),
      caducaEl: serializer.fromJson<DateTime?>(json['caducaEl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      origen: serializer.fromJson<String>(json['origen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productoId': serializer.toJson<String>(productoId),
      'cantidad': serializer.toJson<double>(cantidad),
      'unidad': serializer.toJson<String>(unidad),
      'caducaEl': serializer.toJson<DateTime?>(caducaEl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'origen': serializer.toJson<String>(origen),
    };
  }

  DespensaItem copyWith({
    String? id,
    String? productoId,
    double? cantidad,
    String? unidad,
    Value<DateTime?> caducaEl = const Value.absent(),
    DateTime? createdAt,
    String? origen,
  }) => DespensaItem(
    id: id ?? this.id,
    productoId: productoId ?? this.productoId,
    cantidad: cantidad ?? this.cantidad,
    unidad: unidad ?? this.unidad,
    caducaEl: caducaEl.present ? caducaEl.value : this.caducaEl,
    createdAt: createdAt ?? this.createdAt,
    origen: origen ?? this.origen,
  );
  DespensaItem copyWithCompanion(DespensaItemsCompanion data) {
    return DespensaItem(
      id: data.id.present ? data.id.value : this.id,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      caducaEl: data.caducaEl.present ? data.caducaEl.value : this.caducaEl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origen: data.origen.present ? data.origen.value : this.origen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DespensaItem(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('unidad: $unidad, ')
          ..write('caducaEl: $caducaEl, ')
          ..write('createdAt: $createdAt, ')
          ..write('origen: $origen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productoId,
    cantidad,
    unidad,
    caducaEl,
    createdAt,
    origen,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DespensaItem &&
          other.id == this.id &&
          other.productoId == this.productoId &&
          other.cantidad == this.cantidad &&
          other.unidad == this.unidad &&
          other.caducaEl == this.caducaEl &&
          other.createdAt == this.createdAt &&
          other.origen == this.origen);
}

class DespensaItemsCompanion extends UpdateCompanion<DespensaItem> {
  final Value<String> id;
  final Value<String> productoId;
  final Value<double> cantidad;
  final Value<String> unidad;
  final Value<DateTime?> caducaEl;
  final Value<DateTime> createdAt;
  final Value<String> origen;
  final Value<int> rowid;
  const DespensaItemsCompanion({
    this.id = const Value.absent(),
    this.productoId = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.unidad = const Value.absent(),
    this.caducaEl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DespensaItemsCompanion.insert({
    required String id,
    required String productoId,
    this.cantidad = const Value.absent(),
    this.unidad = const Value.absent(),
    this.caducaEl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productoId = Value(productoId);
  static Insertable<DespensaItem> custom({
    Expression<String>? id,
    Expression<String>? productoId,
    Expression<double>? cantidad,
    Expression<String>? unidad,
    Expression<DateTime>? caducaEl,
    Expression<DateTime>? createdAt,
    Expression<String>? origen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productoId != null) 'producto_id': productoId,
      if (cantidad != null) 'cantidad': cantidad,
      if (unidad != null) 'unidad': unidad,
      if (caducaEl != null) 'caduca_el': caducaEl,
      if (createdAt != null) 'created_at': createdAt,
      if (origen != null) 'origen': origen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DespensaItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? productoId,
    Value<double>? cantidad,
    Value<String>? unidad,
    Value<DateTime?>? caducaEl,
    Value<DateTime>? createdAt,
    Value<String>? origen,
    Value<int>? rowid,
  }) {
    return DespensaItemsCompanion(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      cantidad: cantidad ?? this.cantidad,
      unidad: unidad ?? this.unidad,
      caducaEl: caducaEl ?? this.caducaEl,
      createdAt: createdAt ?? this.createdAt,
      origen: origen ?? this.origen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<double>(cantidad.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(unidad.value);
    }
    if (caducaEl.present) {
      map['caduca_el'] = Variable<DateTime>(caducaEl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (origen.present) {
      map['origen'] = Variable<String>(origen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DespensaItemsCompanion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('unidad: $unidad, ')
          ..write('caducaEl: $caducaEl, ')
          ..write('createdAt: $createdAt, ')
          ..write('origen: $origen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListaPendientesTable extends ListaPendientes
    with TableInfo<$ListaPendientesTable, ListaPendiente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListaPendientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreNormalizadoMeta = const VerificationMeta(
    'nombreNormalizado',
  );
  @override
  late final GeneratedColumn<String> nombreNormalizado =
      GeneratedColumn<String>(
        'nombre_normalizado',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _offBarcodeMeta = const VerificationMeta(
    'offBarcode',
  );
  @override
  late final GeneratedColumn<String> offBarcode = GeneratedColumn<String>(
    'off_barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _origenMeta = const VerificationMeta('origen');
  @override
  late final GeneratedColumn<String> origen = GeneratedColumn<String>(
    'origen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    nombreNormalizado,
    offBarcode,
    createdAt,
    origen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lista_pendientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListaPendiente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('nombre_normalizado')) {
      context.handle(
        _nombreNormalizadoMeta,
        nombreNormalizado.isAcceptableOrUnknown(
          data['nombre_normalizado']!,
          _nombreNormalizadoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nombreNormalizadoMeta);
    }
    if (data.containsKey('off_barcode')) {
      context.handle(
        _offBarcodeMeta,
        offBarcode.isAcceptableOrUnknown(data['off_barcode']!, _offBarcodeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('origen')) {
      context.handle(
        _origenMeta,
        origen.isAcceptableOrUnknown(data['origen']!, _origenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListaPendiente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListaPendiente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      nombreNormalizado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_normalizado'],
      )!,
      offBarcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}off_barcode'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      origen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origen'],
      )!,
    );
  }

  @override
  $ListaPendientesTable createAlias(String alias) {
    return $ListaPendientesTable(attachedDatabase, alias);
  }
}

class ListaPendiente extends DataClass implements Insertable<ListaPendiente> {
  final String id;
  final String nombre;
  final String nombreNormalizado;
  final String? offBarcode;
  final DateTime createdAt;
  final String origen;
  const ListaPendiente({
    required this.id,
    required this.nombre,
    required this.nombreNormalizado,
    this.offBarcode,
    required this.createdAt,
    required this.origen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['nombre_normalizado'] = Variable<String>(nombreNormalizado);
    if (!nullToAbsent || offBarcode != null) {
      map['off_barcode'] = Variable<String>(offBarcode);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['origen'] = Variable<String>(origen);
    return map;
  }

  ListaPendientesCompanion toCompanion(bool nullToAbsent) {
    return ListaPendientesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      nombreNormalizado: Value(nombreNormalizado),
      offBarcode: offBarcode == null && nullToAbsent
          ? const Value.absent()
          : Value(offBarcode),
      createdAt: Value(createdAt),
      origen: Value(origen),
    );
  }

  factory ListaPendiente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListaPendiente(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      nombreNormalizado: serializer.fromJson<String>(json['nombreNormalizado']),
      offBarcode: serializer.fromJson<String?>(json['offBarcode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      origen: serializer.fromJson<String>(json['origen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'nombreNormalizado': serializer.toJson<String>(nombreNormalizado),
      'offBarcode': serializer.toJson<String?>(offBarcode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'origen': serializer.toJson<String>(origen),
    };
  }

  ListaPendiente copyWith({
    String? id,
    String? nombre,
    String? nombreNormalizado,
    Value<String?> offBarcode = const Value.absent(),
    DateTime? createdAt,
    String? origen,
  }) => ListaPendiente(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    nombreNormalizado: nombreNormalizado ?? this.nombreNormalizado,
    offBarcode: offBarcode.present ? offBarcode.value : this.offBarcode,
    createdAt: createdAt ?? this.createdAt,
    origen: origen ?? this.origen,
  );
  ListaPendiente copyWithCompanion(ListaPendientesCompanion data) {
    return ListaPendiente(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      nombreNormalizado: data.nombreNormalizado.present
          ? data.nombreNormalizado.value
          : this.nombreNormalizado,
      offBarcode: data.offBarcode.present
          ? data.offBarcode.value
          : this.offBarcode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origen: data.origen.present ? data.origen.value : this.origen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListaPendiente(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('nombreNormalizado: $nombreNormalizado, ')
          ..write('offBarcode: $offBarcode, ')
          ..write('createdAt: $createdAt, ')
          ..write('origen: $origen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombre, nombreNormalizado, offBarcode, createdAt, origen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListaPendiente &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.nombreNormalizado == this.nombreNormalizado &&
          other.offBarcode == this.offBarcode &&
          other.createdAt == this.createdAt &&
          other.origen == this.origen);
}

class ListaPendientesCompanion extends UpdateCompanion<ListaPendiente> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<String> nombreNormalizado;
  final Value<String?> offBarcode;
  final Value<DateTime> createdAt;
  final Value<String> origen;
  final Value<int> rowid;
  const ListaPendientesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.nombreNormalizado = const Value.absent(),
    this.offBarcode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListaPendientesCompanion.insert({
    required String id,
    required String nombre,
    required String nombreNormalizado,
    this.offBarcode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       nombreNormalizado = Value(nombreNormalizado);
  static Insertable<ListaPendiente> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? nombreNormalizado,
    Expression<String>? offBarcode,
    Expression<DateTime>? createdAt,
    Expression<String>? origen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (nombreNormalizado != null) 'nombre_normalizado': nombreNormalizado,
      if (offBarcode != null) 'off_barcode': offBarcode,
      if (createdAt != null) 'created_at': createdAt,
      if (origen != null) 'origen': origen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListaPendientesCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<String>? nombreNormalizado,
    Value<String?>? offBarcode,
    Value<DateTime>? createdAt,
    Value<String>? origen,
    Value<int>? rowid,
  }) {
    return ListaPendientesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      nombreNormalizado: nombreNormalizado ?? this.nombreNormalizado,
      offBarcode: offBarcode ?? this.offBarcode,
      createdAt: createdAt ?? this.createdAt,
      origen: origen ?? this.origen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (nombreNormalizado.present) {
      map['nombre_normalizado'] = Variable<String>(nombreNormalizado.value);
    }
    if (offBarcode.present) {
      map['off_barcode'] = Variable<String>(offBarcode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (origen.present) {
      map['origen'] = Variable<String>(origen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListaPendientesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('nombreNormalizado: $nombreNormalizado, ')
          ..write('offBarcode: $offBarcode, ')
          ..write('createdAt: $createdAt, ')
          ..write('origen: $origen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProductosTable productos = $ProductosTable(this);
  late final $DespensaItemsTable despensaItems = $DespensaItemsTable(this);
  late final $ListaPendientesTable listaPendientes = $ListaPendientesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    productos,
    despensaItems,
    listaPendientes,
  ];
}

typedef $$ProductosTableCreateCompanionBuilder =
    ProductosCompanion Function({
      required String id,
      required String nombre,
      Value<String?> offBarcode,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ProductosTableUpdateCompanionBuilder =
    ProductosCompanion Function({
      Value<String> id,
      Value<String> nombre,
      Value<String?> offBarcode,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ProductosTableReferences
    extends BaseReferences<_$AppDatabase, $ProductosTable, Producto> {
  $$ProductosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DespensaItemsTable, List<DespensaItem>>
  _despensaItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.despensaItems,
    aliasName: 'productos__id__despensa_items__producto_id',
  );

  $$DespensaItemsTableProcessedTableManager get despensaItemsRefs {
    final manager = $$DespensaItemsTableTableManager(
      $_db,
      $_db.despensaItems,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_despensaItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductosTableFilterComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get offBarcode => $composableBuilder(
    column: $table.offBarcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> despensaItemsRefs(
    Expression<bool> Function($$DespensaItemsTableFilterComposer f) f,
  ) {
    final $$DespensaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.despensaItems,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DespensaItemsTableFilterComposer(
            $db: $db,
            $table: $db.despensaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get offBarcode => $composableBuilder(
    column: $table.offBarcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductosTable> {
  $$ProductosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get offBarcode => $composableBuilder(
    column: $table.offBarcode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> despensaItemsRefs<T extends Object>(
    Expression<T> Function($$DespensaItemsTableAnnotationComposer a) f,
  ) {
    final $$DespensaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.despensaItems,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DespensaItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.despensaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductosTable,
          Producto,
          $$ProductosTableFilterComposer,
          $$ProductosTableOrderingComposer,
          $$ProductosTableAnnotationComposer,
          $$ProductosTableCreateCompanionBuilder,
          $$ProductosTableUpdateCompanionBuilder,
          (Producto, $$ProductosTableReferences),
          Producto,
          PrefetchHooks Function({bool despensaItemsRefs})
        > {
  $$ProductosTableTableManager(_$AppDatabase db, $ProductosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String?> offBarcode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCompanion(
                id: id,
                nombre: nombre,
                offBarcode: offBarcode,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                Value<String?> offBarcode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCompanion.insert(
                id: id,
                nombre: nombre,
                offBarcode: offBarcode,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductosTable, Producto>(table),
                  $$ProductosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({despensaItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (despensaItemsRefs) db.despensaItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (despensaItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Producto,
                      $ProductosTable,
                      DespensaItem,
                      $DespensaItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ProductosTableReferences
                          ._despensaItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ProductosTableReferences(
                            db,
                            table,
                            p0,
                          ).despensaItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'producto_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProductosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductosTable,
      Producto,
      $$ProductosTableFilterComposer,
      $$ProductosTableOrderingComposer,
      $$ProductosTableAnnotationComposer,
      $$ProductosTableCreateCompanionBuilder,
      $$ProductosTableUpdateCompanionBuilder,
      (Producto, $$ProductosTableReferences),
      Producto,
      PrefetchHooks Function({bool despensaItemsRefs})
    >;
typedef $$DespensaItemsTableCreateCompanionBuilder =
    DespensaItemsCompanion Function({
      required String id,
      required String productoId,
      Value<double> cantidad,
      Value<String> unidad,
      Value<DateTime?> caducaEl,
      Value<DateTime> createdAt,
      Value<String> origen,
      Value<int> rowid,
    });
typedef $$DespensaItemsTableUpdateCompanionBuilder =
    DespensaItemsCompanion Function({
      Value<String> id,
      Value<String> productoId,
      Value<double> cantidad,
      Value<String> unidad,
      Value<DateTime?> caducaEl,
      Value<DateTime> createdAt,
      Value<String> origen,
      Value<int> rowid,
    });

final class $$DespensaItemsTableReferences
    extends BaseReferences<_$AppDatabase, $DespensaItemsTable, DespensaItem> {
  $$DespensaItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductosTable _productoIdTable(_$AppDatabase db) =>
      db.productos.createAlias('despensa_items__producto_id__productos__id');

  $$ProductosTableProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $$ProductosTableTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DespensaItemsTableFilterComposer
    extends Composer<_$AppDatabase, $DespensaItemsTable> {
  $$DespensaItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get caducaEl => $composableBuilder(
    column: $table.caducaEl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductosTableFilterComposer get productoId {
    final $$ProductosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespensaItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $DespensaItemsTable> {
  $$DespensaItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get caducaEl => $composableBuilder(
    column: $table.caducaEl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductosTableOrderingComposer get productoId {
    final $$ProductosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespensaItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DespensaItemsTable> {
  $$DespensaItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<DateTime> get caducaEl =>
      $composableBuilder(column: $table.caducaEl, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origen =>
      $composableBuilder(column: $table.origen, builder: (column) => column);

  $$ProductosTableAnnotationComposer get productoId {
    final $$ProductosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductosTableAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DespensaItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DespensaItemsTable,
          DespensaItem,
          $$DespensaItemsTableFilterComposer,
          $$DespensaItemsTableOrderingComposer,
          $$DespensaItemsTableAnnotationComposer,
          $$DespensaItemsTableCreateCompanionBuilder,
          $$DespensaItemsTableUpdateCompanionBuilder,
          (DespensaItem, $$DespensaItemsTableReferences),
          DespensaItem,
          PrefetchHooks Function({bool productoId})
        > {
  $$DespensaItemsTableTableManager(_$AppDatabase db, $DespensaItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DespensaItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DespensaItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DespensaItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<double> cantidad = const Value.absent(),
                Value<String> unidad = const Value.absent(),
                Value<DateTime?> caducaEl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> origen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DespensaItemsCompanion(
                id: id,
                productoId: productoId,
                cantidad: cantidad,
                unidad: unidad,
                caducaEl: caducaEl,
                createdAt: createdAt,
                origen: origen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productoId,
                Value<double> cantidad = const Value.absent(),
                Value<String> unidad = const Value.absent(),
                Value<DateTime?> caducaEl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> origen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DespensaItemsCompanion.insert(
                id: id,
                productoId: productoId,
                cantidad: cantidad,
                unidad: unidad,
                caducaEl: caducaEl,
                createdAt: createdAt,
                origen: origen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DespensaItemsTable, DespensaItem>(table),
                  $$DespensaItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productoId,
                                referencedTable: $$DespensaItemsTableReferences
                                    ._productoIdTable(db),
                                referencedColumn: $$DespensaItemsTableReferences
                                    ._productoIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DespensaItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DespensaItemsTable,
      DespensaItem,
      $$DespensaItemsTableFilterComposer,
      $$DespensaItemsTableOrderingComposer,
      $$DespensaItemsTableAnnotationComposer,
      $$DespensaItemsTableCreateCompanionBuilder,
      $$DespensaItemsTableUpdateCompanionBuilder,
      (DespensaItem, $$DespensaItemsTableReferences),
      DespensaItem,
      PrefetchHooks Function({bool productoId})
    >;
typedef $$ListaPendientesTableCreateCompanionBuilder =
    ListaPendientesCompanion Function({
      required String id,
      required String nombre,
      required String nombreNormalizado,
      Value<String?> offBarcode,
      Value<DateTime> createdAt,
      Value<String> origen,
      Value<int> rowid,
    });
typedef $$ListaPendientesTableUpdateCompanionBuilder =
    ListaPendientesCompanion Function({
      Value<String> id,
      Value<String> nombre,
      Value<String> nombreNormalizado,
      Value<String?> offBarcode,
      Value<DateTime> createdAt,
      Value<String> origen,
      Value<int> rowid,
    });

class $$ListaPendientesTableFilterComposer
    extends Composer<_$AppDatabase, $ListaPendientesTable> {
  $$ListaPendientesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get offBarcode => $composableBuilder(
    column: $table.offBarcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListaPendientesTableOrderingComposer
    extends Composer<_$AppDatabase, $ListaPendientesTable> {
  $$ListaPendientesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get offBarcode => $composableBuilder(
    column: $table.offBarcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListaPendientesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListaPendientesTable> {
  $$ListaPendientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get nombreNormalizado => $composableBuilder(
    column: $table.nombreNormalizado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get offBarcode => $composableBuilder(
    column: $table.offBarcode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origen =>
      $composableBuilder(column: $table.origen, builder: (column) => column);
}

class $$ListaPendientesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListaPendientesTable,
          ListaPendiente,
          $$ListaPendientesTableFilterComposer,
          $$ListaPendientesTableOrderingComposer,
          $$ListaPendientesTableAnnotationComposer,
          $$ListaPendientesTableCreateCompanionBuilder,
          $$ListaPendientesTableUpdateCompanionBuilder,
          (
            ListaPendiente,
            BaseReferences<
              _$AppDatabase,
              $ListaPendientesTable,
              ListaPendiente
            >,
          ),
          ListaPendiente,
          PrefetchHooks Function()
        > {
  $$ListaPendientesTableTableManager(
    _$AppDatabase db,
    $ListaPendientesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListaPendientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListaPendientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListaPendientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> nombreNormalizado = const Value.absent(),
                Value<String?> offBarcode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> origen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListaPendientesCompanion(
                id: id,
                nombre: nombre,
                nombreNormalizado: nombreNormalizado,
                offBarcode: offBarcode,
                createdAt: createdAt,
                origen: origen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                required String nombreNormalizado,
                Value<String?> offBarcode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> origen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListaPendientesCompanion.insert(
                id: id,
                nombre: nombre,
                nombreNormalizado: nombreNormalizado,
                offBarcode: offBarcode,
                createdAt: createdAt,
                origen: origen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListaPendientesTable, ListaPendiente>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ListaPendientesTable,
                    ListaPendiente
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListaPendientesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListaPendientesTable,
      ListaPendiente,
      $$ListaPendientesTableFilterComposer,
      $$ListaPendientesTableOrderingComposer,
      $$ListaPendientesTableAnnotationComposer,
      $$ListaPendientesTableCreateCompanionBuilder,
      $$ListaPendientesTableUpdateCompanionBuilder,
      (
        ListaPendiente,
        BaseReferences<_$AppDatabase, $ListaPendientesTable, ListaPendiente>,
      ),
      ListaPendiente,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProductosTableTableManager get productos =>
      $$ProductosTableTableManager(_db, _db.productos);
  $$DespensaItemsTableTableManager get despensaItems =>
      $$DespensaItemsTableTableManager(_db, _db.despensaItems);
  $$ListaPendientesTableTableManager get listaPendientes =>
      $$ListaPendientesTableTableManager(_db, _db.listaPendientes);
}
