// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_local.dart';

// ignore_for_file: type=lint
class $SectoresTable extends Sectores with TableInfo<$SectoresTable, Sectore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SectoresTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, orden];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sectores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sectore> instance, {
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
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sectore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sectore(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
    );
  }

  @override
  $SectoresTable createAlias(String alias) {
    return $SectoresTable(attachedDatabase, alias);
  }
}

class Sectore extends DataClass implements Insertable<Sectore> {
  final String id;
  final String nombre;
  final int orden;
  const Sectore({required this.id, required this.nombre, required this.orden});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  SectoresCompanion toCompanion(bool nullToAbsent) {
    return SectoresCompanion(
      id: Value(id),
      nombre: Value(nombre),
      orden: Value(orden),
    );
  }

  factory Sectore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sectore(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'orden': serializer.toJson<int>(orden),
    };
  }

  Sectore copyWith({String? id, String? nombre, int? orden}) => Sectore(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    orden: orden ?? this.orden,
  );
  Sectore copyWithCompanion(SectoresCompanion data) {
    return Sectore(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sectore(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, orden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sectore &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.orden == this.orden);
}

class SectoresCompanion extends UpdateCompanion<Sectore> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<int> orden;
  final Value<int> rowid;
  const SectoresCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SectoresCompanion.insert({
    required String id,
    required String nombre,
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre);
  static Insertable<Sectore> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SectoresCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<int>? orden,
    Value<int>? rowid,
  }) {
    return SectoresCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      orden: orden ?? this.orden,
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
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SectoresCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClientesTable extends Clientes with TableInfo<$ClientesTable, Cliente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cedulaMeta = const VerificationMeta('cedula');
  @override
  late final GeneratedColumn<String> cedula = GeneratedColumn<String>(
    'cedula',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombresMeta = const VerificationMeta(
    'nombres',
  );
  @override
  late final GeneratedColumn<String> nombres = GeneratedColumn<String>(
    'nombres',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _apellidosMeta = const VerificationMeta(
    'apellidos',
  );
  @override
  late final GeneratedColumn<String> apellidos = GeneratedColumn<String>(
    'apellidos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telefonoMeta = const VerificationMeta(
    'telefono',
  );
  @override
  late final GeneratedColumn<String> telefono = GeneratedColumn<String>(
    'telefono',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _direccionMeta = const VerificationMeta(
    'direccion',
  );
  @override
  late final GeneratedColumn<String> direccion = GeneratedColumn<String>(
    'direccion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenciaMeta = const VerificationMeta(
    'referencia',
  );
  @override
  late final GeneratedColumn<String> referencia = GeneratedColumn<String>(
    'referencia',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sectorIdMeta = const VerificationMeta(
    'sectorId',
  );
  @override
  late final GeneratedColumn<String> sectorId = GeneratedColumn<String>(
    'sector_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cedula,
    nombres,
    apellidos,
    telefono,
    direccion,
    referencia,
    sectorId,
    latitud,
    longitud,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cliente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('cedula')) {
      context.handle(
        _cedulaMeta,
        cedula.isAcceptableOrUnknown(data['cedula']!, _cedulaMeta),
      );
    } else if (isInserting) {
      context.missing(_cedulaMeta);
    }
    if (data.containsKey('nombres')) {
      context.handle(
        _nombresMeta,
        nombres.isAcceptableOrUnknown(data['nombres']!, _nombresMeta),
      );
    } else if (isInserting) {
      context.missing(_nombresMeta);
    }
    if (data.containsKey('apellidos')) {
      context.handle(
        _apellidosMeta,
        apellidos.isAcceptableOrUnknown(data['apellidos']!, _apellidosMeta),
      );
    } else if (isInserting) {
      context.missing(_apellidosMeta);
    }
    if (data.containsKey('telefono')) {
      context.handle(
        _telefonoMeta,
        telefono.isAcceptableOrUnknown(data['telefono']!, _telefonoMeta),
      );
    }
    if (data.containsKey('direccion')) {
      context.handle(
        _direccionMeta,
        direccion.isAcceptableOrUnknown(data['direccion']!, _direccionMeta),
      );
    } else if (isInserting) {
      context.missing(_direccionMeta);
    }
    if (data.containsKey('referencia')) {
      context.handle(
        _referenciaMeta,
        referencia.isAcceptableOrUnknown(data['referencia']!, _referenciaMeta),
      );
    }
    if (data.containsKey('sector_id')) {
      context.handle(
        _sectorIdMeta,
        sectorId.isAcceptableOrUnknown(data['sector_id']!, _sectorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectorIdMeta);
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cliente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cliente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cedula: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cedula'],
      )!,
      nombres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombres'],
      )!,
      apellidos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apellidos'],
      )!,
      telefono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefono'],
      ),
      direccion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direccion'],
      )!,
      referencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referencia'],
      ),
      sectorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sector_id'],
      )!,
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      ),
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      ),
    );
  }

  @override
  $ClientesTable createAlias(String alias) {
    return $ClientesTable(attachedDatabase, alias);
  }
}

class Cliente extends DataClass implements Insertable<Cliente> {
  final String id;
  final String cedula;
  final String nombres;
  final String apellidos;
  final String? telefono;
  final String direccion;
  final String? referencia;
  final String sectorId;
  final double? latitud;
  final double? longitud;
  const Cliente({
    required this.id,
    required this.cedula,
    required this.nombres,
    required this.apellidos,
    this.telefono,
    required this.direccion,
    this.referencia,
    required this.sectorId,
    this.latitud,
    this.longitud,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['cedula'] = Variable<String>(cedula);
    map['nombres'] = Variable<String>(nombres);
    map['apellidos'] = Variable<String>(apellidos);
    if (!nullToAbsent || telefono != null) {
      map['telefono'] = Variable<String>(telefono);
    }
    map['direccion'] = Variable<String>(direccion);
    if (!nullToAbsent || referencia != null) {
      map['referencia'] = Variable<String>(referencia);
    }
    map['sector_id'] = Variable<String>(sectorId);
    if (!nullToAbsent || latitud != null) {
      map['latitud'] = Variable<double>(latitud);
    }
    if (!nullToAbsent || longitud != null) {
      map['longitud'] = Variable<double>(longitud);
    }
    return map;
  }

  ClientesCompanion toCompanion(bool nullToAbsent) {
    return ClientesCompanion(
      id: Value(id),
      cedula: Value(cedula),
      nombres: Value(nombres),
      apellidos: Value(apellidos),
      telefono: telefono == null && nullToAbsent
          ? const Value.absent()
          : Value(telefono),
      direccion: Value(direccion),
      referencia: referencia == null && nullToAbsent
          ? const Value.absent()
          : Value(referencia),
      sectorId: Value(sectorId),
      latitud: latitud == null && nullToAbsent
          ? const Value.absent()
          : Value(latitud),
      longitud: longitud == null && nullToAbsent
          ? const Value.absent()
          : Value(longitud),
    );
  }

  factory Cliente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cliente(
      id: serializer.fromJson<String>(json['id']),
      cedula: serializer.fromJson<String>(json['cedula']),
      nombres: serializer.fromJson<String>(json['nombres']),
      apellidos: serializer.fromJson<String>(json['apellidos']),
      telefono: serializer.fromJson<String?>(json['telefono']),
      direccion: serializer.fromJson<String>(json['direccion']),
      referencia: serializer.fromJson<String?>(json['referencia']),
      sectorId: serializer.fromJson<String>(json['sectorId']),
      latitud: serializer.fromJson<double?>(json['latitud']),
      longitud: serializer.fromJson<double?>(json['longitud']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cedula': serializer.toJson<String>(cedula),
      'nombres': serializer.toJson<String>(nombres),
      'apellidos': serializer.toJson<String>(apellidos),
      'telefono': serializer.toJson<String?>(telefono),
      'direccion': serializer.toJson<String>(direccion),
      'referencia': serializer.toJson<String?>(referencia),
      'sectorId': serializer.toJson<String>(sectorId),
      'latitud': serializer.toJson<double?>(latitud),
      'longitud': serializer.toJson<double?>(longitud),
    };
  }

  Cliente copyWith({
    String? id,
    String? cedula,
    String? nombres,
    String? apellidos,
    Value<String?> telefono = const Value.absent(),
    String? direccion,
    Value<String?> referencia = const Value.absent(),
    String? sectorId,
    Value<double?> latitud = const Value.absent(),
    Value<double?> longitud = const Value.absent(),
  }) => Cliente(
    id: id ?? this.id,
    cedula: cedula ?? this.cedula,
    nombres: nombres ?? this.nombres,
    apellidos: apellidos ?? this.apellidos,
    telefono: telefono.present ? telefono.value : this.telefono,
    direccion: direccion ?? this.direccion,
    referencia: referencia.present ? referencia.value : this.referencia,
    sectorId: sectorId ?? this.sectorId,
    latitud: latitud.present ? latitud.value : this.latitud,
    longitud: longitud.present ? longitud.value : this.longitud,
  );
  Cliente copyWithCompanion(ClientesCompanion data) {
    return Cliente(
      id: data.id.present ? data.id.value : this.id,
      cedula: data.cedula.present ? data.cedula.value : this.cedula,
      nombres: data.nombres.present ? data.nombres.value : this.nombres,
      apellidos: data.apellidos.present ? data.apellidos.value : this.apellidos,
      telefono: data.telefono.present ? data.telefono.value : this.telefono,
      direccion: data.direccion.present ? data.direccion.value : this.direccion,
      referencia: data.referencia.present
          ? data.referencia.value
          : this.referencia,
      sectorId: data.sectorId.present ? data.sectorId.value : this.sectorId,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cliente(')
          ..write('id: $id, ')
          ..write('cedula: $cedula, ')
          ..write('nombres: $nombres, ')
          ..write('apellidos: $apellidos, ')
          ..write('telefono: $telefono, ')
          ..write('direccion: $direccion, ')
          ..write('referencia: $referencia, ')
          ..write('sectorId: $sectorId, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cedula,
    nombres,
    apellidos,
    telefono,
    direccion,
    referencia,
    sectorId,
    latitud,
    longitud,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cliente &&
          other.id == this.id &&
          other.cedula == this.cedula &&
          other.nombres == this.nombres &&
          other.apellidos == this.apellidos &&
          other.telefono == this.telefono &&
          other.direccion == this.direccion &&
          other.referencia == this.referencia &&
          other.sectorId == this.sectorId &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud);
}

class ClientesCompanion extends UpdateCompanion<Cliente> {
  final Value<String> id;
  final Value<String> cedula;
  final Value<String> nombres;
  final Value<String> apellidos;
  final Value<String?> telefono;
  final Value<String> direccion;
  final Value<String?> referencia;
  final Value<String> sectorId;
  final Value<double?> latitud;
  final Value<double?> longitud;
  final Value<int> rowid;
  const ClientesCompanion({
    this.id = const Value.absent(),
    this.cedula = const Value.absent(),
    this.nombres = const Value.absent(),
    this.apellidos = const Value.absent(),
    this.telefono = const Value.absent(),
    this.direccion = const Value.absent(),
    this.referencia = const Value.absent(),
    this.sectorId = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientesCompanion.insert({
    required String id,
    required String cedula,
    required String nombres,
    required String apellidos,
    this.telefono = const Value.absent(),
    required String direccion,
    this.referencia = const Value.absent(),
    required String sectorId,
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cedula = Value(cedula),
       nombres = Value(nombres),
       apellidos = Value(apellidos),
       direccion = Value(direccion),
       sectorId = Value(sectorId);
  static Insertable<Cliente> custom({
    Expression<String>? id,
    Expression<String>? cedula,
    Expression<String>? nombres,
    Expression<String>? apellidos,
    Expression<String>? telefono,
    Expression<String>? direccion,
    Expression<String>? referencia,
    Expression<String>? sectorId,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cedula != null) 'cedula': cedula,
      if (nombres != null) 'nombres': nombres,
      if (apellidos != null) 'apellidos': apellidos,
      if (telefono != null) 'telefono': telefono,
      if (direccion != null) 'direccion': direccion,
      if (referencia != null) 'referencia': referencia,
      if (sectorId != null) 'sector_id': sectorId,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientesCompanion copyWith({
    Value<String>? id,
    Value<String>? cedula,
    Value<String>? nombres,
    Value<String>? apellidos,
    Value<String?>? telefono,
    Value<String>? direccion,
    Value<String?>? referencia,
    Value<String>? sectorId,
    Value<double?>? latitud,
    Value<double?>? longitud,
    Value<int>? rowid,
  }) {
    return ClientesCompanion(
      id: id ?? this.id,
      cedula: cedula ?? this.cedula,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      referencia: referencia ?? this.referencia,
      sectorId: sectorId ?? this.sectorId,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cedula.present) {
      map['cedula'] = Variable<String>(cedula.value);
    }
    if (nombres.present) {
      map['nombres'] = Variable<String>(nombres.value);
    }
    if (apellidos.present) {
      map['apellidos'] = Variable<String>(apellidos.value);
    }
    if (telefono.present) {
      map['telefono'] = Variable<String>(telefono.value);
    }
    if (direccion.present) {
      map['direccion'] = Variable<String>(direccion.value);
    }
    if (referencia.present) {
      map['referencia'] = Variable<String>(referencia.value);
    }
    if (sectorId.present) {
      map['sector_id'] = Variable<String>(sectorId.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientesCompanion(')
          ..write('id: $id, ')
          ..write('cedula: $cedula, ')
          ..write('nombres: $nombres, ')
          ..write('apellidos: $apellidos, ')
          ..write('telefono: $telefono, ')
          ..write('direccion: $direccion, ')
          ..write('referencia: $referencia, ')
          ..write('sectorId: $sectorId, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CreditosTable extends Creditos with TableInfo<$CreditosTable, Credito> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<int> numero = GeneratedColumn<int>(
    'numero',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frecuenciaMeta = const VerificationMeta(
    'frecuencia',
  );
  @override
  late final GeneratedColumn<String> frecuencia = GeneratedColumn<String>(
    'frecuencia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plazoMeta = const VerificationMeta('plazo');
  @override
  late final GeneratedColumn<int> plazo = GeneratedColumn<int>(
    'plazo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuotaMensualMeta = const VerificationMeta(
    'cuotaMensual',
  );
  @override
  late final GeneratedColumn<int> cuotaMensual = GeneratedColumn<int>(
    'cuota_mensual',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoMeta = const VerificationMeta('saldo');
  @override
  late final GeneratedColumn<int> saldo = GeneratedColumn<int>(
    'saldo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaCreditoMeta = const VerificationMeta(
    'fechaCredito',
  );
  @override
  late final GeneratedColumn<DateTime> fechaCredito = GeneratedColumn<DateTime>(
    'fecha_credito',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _articulosMeta = const VerificationMeta(
    'articulos',
  );
  @override
  late final GeneratedColumn<String> articulos = GeneratedColumn<String>(
    'articulos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    numero,
    clienteId,
    frecuencia,
    plazo,
    cuotaMensual,
    saldo,
    estado,
    fechaCredito,
    articulos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'creditos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Credito> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    } else if (isInserting) {
      context.missing(_numeroMeta);
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('frecuencia')) {
      context.handle(
        _frecuenciaMeta,
        frecuencia.isAcceptableOrUnknown(data['frecuencia']!, _frecuenciaMeta),
      );
    } else if (isInserting) {
      context.missing(_frecuenciaMeta);
    }
    if (data.containsKey('plazo')) {
      context.handle(
        _plazoMeta,
        plazo.isAcceptableOrUnknown(data['plazo']!, _plazoMeta),
      );
    } else if (isInserting) {
      context.missing(_plazoMeta);
    }
    if (data.containsKey('cuota_mensual')) {
      context.handle(
        _cuotaMensualMeta,
        cuotaMensual.isAcceptableOrUnknown(
          data['cuota_mensual']!,
          _cuotaMensualMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cuotaMensualMeta);
    }
    if (data.containsKey('saldo')) {
      context.handle(
        _saldoMeta,
        saldo.isAcceptableOrUnknown(data['saldo']!, _saldoMeta),
      );
    } else if (isInserting) {
      context.missing(_saldoMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    } else if (isInserting) {
      context.missing(_estadoMeta);
    }
    if (data.containsKey('fecha_credito')) {
      context.handle(
        _fechaCreditoMeta,
        fechaCredito.isAcceptableOrUnknown(
          data['fecha_credito']!,
          _fechaCreditoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaCreditoMeta);
    }
    if (data.containsKey('articulos')) {
      context.handle(
        _articulosMeta,
        articulos.isAcceptableOrUnknown(data['articulos']!, _articulosMeta),
      );
    } else if (isInserting) {
      context.missing(_articulosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Credito map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Credito(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cliente_id'],
      )!,
      frecuencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frecuencia'],
      )!,
      plazo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plazo'],
      )!,
      cuotaMensual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cuota_mensual'],
      )!,
      saldo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      fechaCredito: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_credito'],
      )!,
      articulos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}articulos'],
      )!,
    );
  }

  @override
  $CreditosTable createAlias(String alias) {
    return $CreditosTable(attachedDatabase, alias);
  }
}

class Credito extends DataClass implements Insertable<Credito> {
  final String id;
  final int numero;
  final String clienteId;
  final String frecuencia;
  final int plazo;
  final int cuotaMensual;
  final int saldo;
  final String estado;
  final DateTime fechaCredito;

  /// Artículos como texto: "Refrigeradora Indurama RI-480 (serie X)"
  final String articulos;
  const Credito({
    required this.id,
    required this.numero,
    required this.clienteId,
    required this.frecuencia,
    required this.plazo,
    required this.cuotaMensual,
    required this.saldo,
    required this.estado,
    required this.fechaCredito,
    required this.articulos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['numero'] = Variable<int>(numero);
    map['cliente_id'] = Variable<String>(clienteId);
    map['frecuencia'] = Variable<String>(frecuencia);
    map['plazo'] = Variable<int>(plazo);
    map['cuota_mensual'] = Variable<int>(cuotaMensual);
    map['saldo'] = Variable<int>(saldo);
    map['estado'] = Variable<String>(estado);
    map['fecha_credito'] = Variable<DateTime>(fechaCredito);
    map['articulos'] = Variable<String>(articulos);
    return map;
  }

  CreditosCompanion toCompanion(bool nullToAbsent) {
    return CreditosCompanion(
      id: Value(id),
      numero: Value(numero),
      clienteId: Value(clienteId),
      frecuencia: Value(frecuencia),
      plazo: Value(plazo),
      cuotaMensual: Value(cuotaMensual),
      saldo: Value(saldo),
      estado: Value(estado),
      fechaCredito: Value(fechaCredito),
      articulos: Value(articulos),
    );
  }

  factory Credito.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Credito(
      id: serializer.fromJson<String>(json['id']),
      numero: serializer.fromJson<int>(json['numero']),
      clienteId: serializer.fromJson<String>(json['clienteId']),
      frecuencia: serializer.fromJson<String>(json['frecuencia']),
      plazo: serializer.fromJson<int>(json['plazo']),
      cuotaMensual: serializer.fromJson<int>(json['cuotaMensual']),
      saldo: serializer.fromJson<int>(json['saldo']),
      estado: serializer.fromJson<String>(json['estado']),
      fechaCredito: serializer.fromJson<DateTime>(json['fechaCredito']),
      articulos: serializer.fromJson<String>(json['articulos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'numero': serializer.toJson<int>(numero),
      'clienteId': serializer.toJson<String>(clienteId),
      'frecuencia': serializer.toJson<String>(frecuencia),
      'plazo': serializer.toJson<int>(plazo),
      'cuotaMensual': serializer.toJson<int>(cuotaMensual),
      'saldo': serializer.toJson<int>(saldo),
      'estado': serializer.toJson<String>(estado),
      'fechaCredito': serializer.toJson<DateTime>(fechaCredito),
      'articulos': serializer.toJson<String>(articulos),
    };
  }

  Credito copyWith({
    String? id,
    int? numero,
    String? clienteId,
    String? frecuencia,
    int? plazo,
    int? cuotaMensual,
    int? saldo,
    String? estado,
    DateTime? fechaCredito,
    String? articulos,
  }) => Credito(
    id: id ?? this.id,
    numero: numero ?? this.numero,
    clienteId: clienteId ?? this.clienteId,
    frecuencia: frecuencia ?? this.frecuencia,
    plazo: plazo ?? this.plazo,
    cuotaMensual: cuotaMensual ?? this.cuotaMensual,
    saldo: saldo ?? this.saldo,
    estado: estado ?? this.estado,
    fechaCredito: fechaCredito ?? this.fechaCredito,
    articulos: articulos ?? this.articulos,
  );
  Credito copyWithCompanion(CreditosCompanion data) {
    return Credito(
      id: data.id.present ? data.id.value : this.id,
      numero: data.numero.present ? data.numero.value : this.numero,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      frecuencia: data.frecuencia.present
          ? data.frecuencia.value
          : this.frecuencia,
      plazo: data.plazo.present ? data.plazo.value : this.plazo,
      cuotaMensual: data.cuotaMensual.present
          ? data.cuotaMensual.value
          : this.cuotaMensual,
      saldo: data.saldo.present ? data.saldo.value : this.saldo,
      estado: data.estado.present ? data.estado.value : this.estado,
      fechaCredito: data.fechaCredito.present
          ? data.fechaCredito.value
          : this.fechaCredito,
      articulos: data.articulos.present ? data.articulos.value : this.articulos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Credito(')
          ..write('id: $id, ')
          ..write('numero: $numero, ')
          ..write('clienteId: $clienteId, ')
          ..write('frecuencia: $frecuencia, ')
          ..write('plazo: $plazo, ')
          ..write('cuotaMensual: $cuotaMensual, ')
          ..write('saldo: $saldo, ')
          ..write('estado: $estado, ')
          ..write('fechaCredito: $fechaCredito, ')
          ..write('articulos: $articulos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    numero,
    clienteId,
    frecuencia,
    plazo,
    cuotaMensual,
    saldo,
    estado,
    fechaCredito,
    articulos,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Credito &&
          other.id == this.id &&
          other.numero == this.numero &&
          other.clienteId == this.clienteId &&
          other.frecuencia == this.frecuencia &&
          other.plazo == this.plazo &&
          other.cuotaMensual == this.cuotaMensual &&
          other.saldo == this.saldo &&
          other.estado == this.estado &&
          other.fechaCredito == this.fechaCredito &&
          other.articulos == this.articulos);
}

class CreditosCompanion extends UpdateCompanion<Credito> {
  final Value<String> id;
  final Value<int> numero;
  final Value<String> clienteId;
  final Value<String> frecuencia;
  final Value<int> plazo;
  final Value<int> cuotaMensual;
  final Value<int> saldo;
  final Value<String> estado;
  final Value<DateTime> fechaCredito;
  final Value<String> articulos;
  final Value<int> rowid;
  const CreditosCompanion({
    this.id = const Value.absent(),
    this.numero = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.frecuencia = const Value.absent(),
    this.plazo = const Value.absent(),
    this.cuotaMensual = const Value.absent(),
    this.saldo = const Value.absent(),
    this.estado = const Value.absent(),
    this.fechaCredito = const Value.absent(),
    this.articulos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CreditosCompanion.insert({
    required String id,
    required int numero,
    required String clienteId,
    required String frecuencia,
    required int plazo,
    required int cuotaMensual,
    required int saldo,
    required String estado,
    required DateTime fechaCredito,
    required String articulos,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       numero = Value(numero),
       clienteId = Value(clienteId),
       frecuencia = Value(frecuencia),
       plazo = Value(plazo),
       cuotaMensual = Value(cuotaMensual),
       saldo = Value(saldo),
       estado = Value(estado),
       fechaCredito = Value(fechaCredito),
       articulos = Value(articulos);
  static Insertable<Credito> custom({
    Expression<String>? id,
    Expression<int>? numero,
    Expression<String>? clienteId,
    Expression<String>? frecuencia,
    Expression<int>? plazo,
    Expression<int>? cuotaMensual,
    Expression<int>? saldo,
    Expression<String>? estado,
    Expression<DateTime>? fechaCredito,
    Expression<String>? articulos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (numero != null) 'numero': numero,
      if (clienteId != null) 'cliente_id': clienteId,
      if (frecuencia != null) 'frecuencia': frecuencia,
      if (plazo != null) 'plazo': plazo,
      if (cuotaMensual != null) 'cuota_mensual': cuotaMensual,
      if (saldo != null) 'saldo': saldo,
      if (estado != null) 'estado': estado,
      if (fechaCredito != null) 'fecha_credito': fechaCredito,
      if (articulos != null) 'articulos': articulos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CreditosCompanion copyWith({
    Value<String>? id,
    Value<int>? numero,
    Value<String>? clienteId,
    Value<String>? frecuencia,
    Value<int>? plazo,
    Value<int>? cuotaMensual,
    Value<int>? saldo,
    Value<String>? estado,
    Value<DateTime>? fechaCredito,
    Value<String>? articulos,
    Value<int>? rowid,
  }) {
    return CreditosCompanion(
      id: id ?? this.id,
      numero: numero ?? this.numero,
      clienteId: clienteId ?? this.clienteId,
      frecuencia: frecuencia ?? this.frecuencia,
      plazo: plazo ?? this.plazo,
      cuotaMensual: cuotaMensual ?? this.cuotaMensual,
      saldo: saldo ?? this.saldo,
      estado: estado ?? this.estado,
      fechaCredito: fechaCredito ?? this.fechaCredito,
      articulos: articulos ?? this.articulos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (numero.present) {
      map['numero'] = Variable<int>(numero.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (frecuencia.present) {
      map['frecuencia'] = Variable<String>(frecuencia.value);
    }
    if (plazo.present) {
      map['plazo'] = Variable<int>(plazo.value);
    }
    if (cuotaMensual.present) {
      map['cuota_mensual'] = Variable<int>(cuotaMensual.value);
    }
    if (saldo.present) {
      map['saldo'] = Variable<int>(saldo.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (fechaCredito.present) {
      map['fecha_credito'] = Variable<DateTime>(fechaCredito.value);
    }
    if (articulos.present) {
      map['articulos'] = Variable<String>(articulos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditosCompanion(')
          ..write('id: $id, ')
          ..write('numero: $numero, ')
          ..write('clienteId: $clienteId, ')
          ..write('frecuencia: $frecuencia, ')
          ..write('plazo: $plazo, ')
          ..write('cuotaMensual: $cuotaMensual, ')
          ..write('saldo: $saldo, ')
          ..write('estado: $estado, ')
          ..write('fechaCredito: $fechaCredito, ')
          ..write('articulos: $articulos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CuotasTable extends Cuotas with TableInfo<$CuotasTable, Cuota> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CuotasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditoIdMeta = const VerificationMeta(
    'creditoId',
  );
  @override
  late final GeneratedColumn<String> creditoId = GeneratedColumn<String>(
    'credito_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<int> numero = GeneratedColumn<int>(
    'numero',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _venceMeta = const VerificationMeta('vence');
  @override
  late final GeneratedColumn<DateTime> vence = GeneratedColumn<DateTime>(
    'vence',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagadoMeta = const VerificationMeta('pagado');
  @override
  late final GeneratedColumn<int> pagado = GeneratedColumn<int>(
    'pagado',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creditoId,
    numero,
    vence,
    valor,
    pagado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cuotas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cuota> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('credito_id')) {
      context.handle(
        _creditoIdMeta,
        creditoId.isAcceptableOrUnknown(data['credito_id']!, _creditoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_creditoIdMeta);
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    } else if (isInserting) {
      context.missing(_numeroMeta);
    }
    if (data.containsKey('vence')) {
      context.handle(
        _venceMeta,
        vence.isAcceptableOrUnknown(data['vence']!, _venceMeta),
      );
    } else if (isInserting) {
      context.missing(_venceMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('pagado')) {
      context.handle(
        _pagadoMeta,
        pagado.isAcceptableOrUnknown(data['pagado']!, _pagadoMeta),
      );
    } else if (isInserting) {
      context.missing(_pagadoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cuota map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cuota(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creditoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}credito_id'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero'],
      )!,
      vence: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}vence'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      pagado: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pagado'],
      )!,
    );
  }

  @override
  $CuotasTable createAlias(String alias) {
    return $CuotasTable(attachedDatabase, alias);
  }
}

class Cuota extends DataClass implements Insertable<Cuota> {
  final String id;
  final String creditoId;
  final int numero;
  final DateTime vence;
  final int valor;
  final int pagado;
  const Cuota({
    required this.id,
    required this.creditoId,
    required this.numero,
    required this.vence,
    required this.valor,
    required this.pagado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['credito_id'] = Variable<String>(creditoId);
    map['numero'] = Variable<int>(numero);
    map['vence'] = Variable<DateTime>(vence);
    map['valor'] = Variable<int>(valor);
    map['pagado'] = Variable<int>(pagado);
    return map;
  }

  CuotasCompanion toCompanion(bool nullToAbsent) {
    return CuotasCompanion(
      id: Value(id),
      creditoId: Value(creditoId),
      numero: Value(numero),
      vence: Value(vence),
      valor: Value(valor),
      pagado: Value(pagado),
    );
  }

  factory Cuota.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cuota(
      id: serializer.fromJson<String>(json['id']),
      creditoId: serializer.fromJson<String>(json['creditoId']),
      numero: serializer.fromJson<int>(json['numero']),
      vence: serializer.fromJson<DateTime>(json['vence']),
      valor: serializer.fromJson<int>(json['valor']),
      pagado: serializer.fromJson<int>(json['pagado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creditoId': serializer.toJson<String>(creditoId),
      'numero': serializer.toJson<int>(numero),
      'vence': serializer.toJson<DateTime>(vence),
      'valor': serializer.toJson<int>(valor),
      'pagado': serializer.toJson<int>(pagado),
    };
  }

  Cuota copyWith({
    String? id,
    String? creditoId,
    int? numero,
    DateTime? vence,
    int? valor,
    int? pagado,
  }) => Cuota(
    id: id ?? this.id,
    creditoId: creditoId ?? this.creditoId,
    numero: numero ?? this.numero,
    vence: vence ?? this.vence,
    valor: valor ?? this.valor,
    pagado: pagado ?? this.pagado,
  );
  Cuota copyWithCompanion(CuotasCompanion data) {
    return Cuota(
      id: data.id.present ? data.id.value : this.id,
      creditoId: data.creditoId.present ? data.creditoId.value : this.creditoId,
      numero: data.numero.present ? data.numero.value : this.numero,
      vence: data.vence.present ? data.vence.value : this.vence,
      valor: data.valor.present ? data.valor.value : this.valor,
      pagado: data.pagado.present ? data.pagado.value : this.pagado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cuota(')
          ..write('id: $id, ')
          ..write('creditoId: $creditoId, ')
          ..write('numero: $numero, ')
          ..write('vence: $vence, ')
          ..write('valor: $valor, ')
          ..write('pagado: $pagado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, creditoId, numero, vence, valor, pagado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cuota &&
          other.id == this.id &&
          other.creditoId == this.creditoId &&
          other.numero == this.numero &&
          other.vence == this.vence &&
          other.valor == this.valor &&
          other.pagado == this.pagado);
}

class CuotasCompanion extends UpdateCompanion<Cuota> {
  final Value<String> id;
  final Value<String> creditoId;
  final Value<int> numero;
  final Value<DateTime> vence;
  final Value<int> valor;
  final Value<int> pagado;
  final Value<int> rowid;
  const CuotasCompanion({
    this.id = const Value.absent(),
    this.creditoId = const Value.absent(),
    this.numero = const Value.absent(),
    this.vence = const Value.absent(),
    this.valor = const Value.absent(),
    this.pagado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CuotasCompanion.insert({
    required String id,
    required String creditoId,
    required int numero,
    required DateTime vence,
    required int valor,
    required int pagado,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creditoId = Value(creditoId),
       numero = Value(numero),
       vence = Value(vence),
       valor = Value(valor),
       pagado = Value(pagado);
  static Insertable<Cuota> custom({
    Expression<String>? id,
    Expression<String>? creditoId,
    Expression<int>? numero,
    Expression<DateTime>? vence,
    Expression<int>? valor,
    Expression<int>? pagado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creditoId != null) 'credito_id': creditoId,
      if (numero != null) 'numero': numero,
      if (vence != null) 'vence': vence,
      if (valor != null) 'valor': valor,
      if (pagado != null) 'pagado': pagado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CuotasCompanion copyWith({
    Value<String>? id,
    Value<String>? creditoId,
    Value<int>? numero,
    Value<DateTime>? vence,
    Value<int>? valor,
    Value<int>? pagado,
    Value<int>? rowid,
  }) {
    return CuotasCompanion(
      id: id ?? this.id,
      creditoId: creditoId ?? this.creditoId,
      numero: numero ?? this.numero,
      vence: vence ?? this.vence,
      valor: valor ?? this.valor,
      pagado: pagado ?? this.pagado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creditoId.present) {
      map['credito_id'] = Variable<String>(creditoId.value);
    }
    if (numero.present) {
      map['numero'] = Variable<int>(numero.value);
    }
    if (vence.present) {
      map['vence'] = Variable<DateTime>(vence.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (pagado.present) {
      map['pagado'] = Variable<int>(pagado.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CuotasCompanion(')
          ..write('id: $id, ')
          ..write('creditoId: $creditoId, ')
          ..write('numero: $numero, ')
          ..write('vence: $vence, ')
          ..write('valor: $valor, ')
          ..write('pagado: $pagado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AbonosTable extends Abonos with TableInfo<$AbonosTable, Abono> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AbonosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditoIdMeta = const VerificationMeta(
    'creditoId',
  );
  @override
  late final GeneratedColumn<String> creditoId = GeneratedColumn<String>(
    'credito_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formaPagoMeta = const VerificationMeta(
    'formaPago',
  );
  @override
  late final GeneratedColumn<String> formaPago = GeneratedColumn<String>(
    'forma_pago',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EFECTIVO'),
  );
  static const VerificationMeta _fechaHoraMeta = const VerificationMeta(
    'fechaHora',
  );
  @override
  late final GeneratedColumn<DateTime> fechaHora = GeneratedColumn<DateTime>(
    'fecha_hora',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeroReciboMeta = const VerificationMeta(
    'numeroRecibo',
  );
  @override
  late final GeneratedColumn<String> numeroRecibo = GeneratedColumn<String>(
    'numero_recibo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observacionMeta = const VerificationMeta(
    'observacion',
  );
  @override
  late final GeneratedColumn<String> observacion = GeneratedColumn<String>(
    'observacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladoMeta = const VerificationMeta(
    'anulado',
  );
  @override
  late final GeneratedColumn<bool> anulado = GeneratedColumn<bool>(
    'anulado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("anulado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _localMeta = const VerificationMeta('local');
  @override
  late final GeneratedColumn<bool> local = GeneratedColumn<bool>(
    'local',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("local" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstadoSync, int> estadoSync =
      GeneratedColumn<int>(
        'estado_sync',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<EstadoSync>($AbonosTable.$converterestadoSync);
  static const VerificationMeta _errorSyncMeta = const VerificationMeta(
    'errorSync',
  );
  @override
  late final GeneratedColumn<String> errorSync = GeneratedColumn<String>(
    'error_sync',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creditoId,
    monto,
    formaPago,
    fechaHora,
    numeroRecibo,
    observacion,
    latitud,
    longitud,
    anulado,
    local,
    estadoSync,
    errorSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'abonos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Abono> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('credito_id')) {
      context.handle(
        _creditoIdMeta,
        creditoId.isAcceptableOrUnknown(data['credito_id']!, _creditoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_creditoIdMeta);
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('forma_pago')) {
      context.handle(
        _formaPagoMeta,
        formaPago.isAcceptableOrUnknown(data['forma_pago']!, _formaPagoMeta),
      );
    }
    if (data.containsKey('fecha_hora')) {
      context.handle(
        _fechaHoraMeta,
        fechaHora.isAcceptableOrUnknown(data['fecha_hora']!, _fechaHoraMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaHoraMeta);
    }
    if (data.containsKey('numero_recibo')) {
      context.handle(
        _numeroReciboMeta,
        numeroRecibo.isAcceptableOrUnknown(
          data['numero_recibo']!,
          _numeroReciboMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_numeroReciboMeta);
    }
    if (data.containsKey('observacion')) {
      context.handle(
        _observacionMeta,
        observacion.isAcceptableOrUnknown(
          data['observacion']!,
          _observacionMeta,
        ),
      );
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    }
    if (data.containsKey('anulado')) {
      context.handle(
        _anuladoMeta,
        anulado.isAcceptableOrUnknown(data['anulado']!, _anuladoMeta),
      );
    }
    if (data.containsKey('local')) {
      context.handle(
        _localMeta,
        local.isAcceptableOrUnknown(data['local']!, _localMeta),
      );
    }
    if (data.containsKey('error_sync')) {
      context.handle(
        _errorSyncMeta,
        errorSync.isAcceptableOrUnknown(data['error_sync']!, _errorSyncMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Abono map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Abono(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      creditoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}credito_id'],
      )!,
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto'],
      )!,
      formaPago: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forma_pago'],
      )!,
      fechaHora: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_hora'],
      )!,
      numeroRecibo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_recibo'],
      )!,
      observacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacion'],
      ),
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      ),
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      ),
      anulado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}anulado'],
      )!,
      local: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}local'],
      )!,
      estadoSync: $AbonosTable.$converterestadoSync.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}estado_sync'],
        )!,
      ),
      errorSync: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_sync'],
      ),
    );
  }

  @override
  $AbonosTable createAlias(String alias) {
    return $AbonosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EstadoSync, int, int> $converterestadoSync =
      const EnumIndexConverter<EstadoSync>(EstadoSync.values);
}

class Abono extends DataClass implements Insertable<Abono> {
  final String id;
  final String creditoId;
  final int monto;
  final String formaPago;
  final DateTime fechaHora;
  final String numeroRecibo;
  final String? observacion;
  final double? latitud;
  final double? longitud;
  final bool anulado;

  /// true si lo registró este teléfono
  final bool local;
  final EstadoSync estadoSync;
  final String? errorSync;
  const Abono({
    required this.id,
    required this.creditoId,
    required this.monto,
    required this.formaPago,
    required this.fechaHora,
    required this.numeroRecibo,
    this.observacion,
    this.latitud,
    this.longitud,
    required this.anulado,
    required this.local,
    required this.estadoSync,
    this.errorSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['credito_id'] = Variable<String>(creditoId);
    map['monto'] = Variable<int>(monto);
    map['forma_pago'] = Variable<String>(formaPago);
    map['fecha_hora'] = Variable<DateTime>(fechaHora);
    map['numero_recibo'] = Variable<String>(numeroRecibo);
    if (!nullToAbsent || observacion != null) {
      map['observacion'] = Variable<String>(observacion);
    }
    if (!nullToAbsent || latitud != null) {
      map['latitud'] = Variable<double>(latitud);
    }
    if (!nullToAbsent || longitud != null) {
      map['longitud'] = Variable<double>(longitud);
    }
    map['anulado'] = Variable<bool>(anulado);
    map['local'] = Variable<bool>(local);
    {
      map['estado_sync'] = Variable<int>(
        $AbonosTable.$converterestadoSync.toSql(estadoSync),
      );
    }
    if (!nullToAbsent || errorSync != null) {
      map['error_sync'] = Variable<String>(errorSync);
    }
    return map;
  }

  AbonosCompanion toCompanion(bool nullToAbsent) {
    return AbonosCompanion(
      id: Value(id),
      creditoId: Value(creditoId),
      monto: Value(monto),
      formaPago: Value(formaPago),
      fechaHora: Value(fechaHora),
      numeroRecibo: Value(numeroRecibo),
      observacion: observacion == null && nullToAbsent
          ? const Value.absent()
          : Value(observacion),
      latitud: latitud == null && nullToAbsent
          ? const Value.absent()
          : Value(latitud),
      longitud: longitud == null && nullToAbsent
          ? const Value.absent()
          : Value(longitud),
      anulado: Value(anulado),
      local: Value(local),
      estadoSync: Value(estadoSync),
      errorSync: errorSync == null && nullToAbsent
          ? const Value.absent()
          : Value(errorSync),
    );
  }

  factory Abono.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Abono(
      id: serializer.fromJson<String>(json['id']),
      creditoId: serializer.fromJson<String>(json['creditoId']),
      monto: serializer.fromJson<int>(json['monto']),
      formaPago: serializer.fromJson<String>(json['formaPago']),
      fechaHora: serializer.fromJson<DateTime>(json['fechaHora']),
      numeroRecibo: serializer.fromJson<String>(json['numeroRecibo']),
      observacion: serializer.fromJson<String?>(json['observacion']),
      latitud: serializer.fromJson<double?>(json['latitud']),
      longitud: serializer.fromJson<double?>(json['longitud']),
      anulado: serializer.fromJson<bool>(json['anulado']),
      local: serializer.fromJson<bool>(json['local']),
      estadoSync: $AbonosTable.$converterestadoSync.fromJson(
        serializer.fromJson<int>(json['estadoSync']),
      ),
      errorSync: serializer.fromJson<String?>(json['errorSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creditoId': serializer.toJson<String>(creditoId),
      'monto': serializer.toJson<int>(monto),
      'formaPago': serializer.toJson<String>(formaPago),
      'fechaHora': serializer.toJson<DateTime>(fechaHora),
      'numeroRecibo': serializer.toJson<String>(numeroRecibo),
      'observacion': serializer.toJson<String?>(observacion),
      'latitud': serializer.toJson<double?>(latitud),
      'longitud': serializer.toJson<double?>(longitud),
      'anulado': serializer.toJson<bool>(anulado),
      'local': serializer.toJson<bool>(local),
      'estadoSync': serializer.toJson<int>(
        $AbonosTable.$converterestadoSync.toJson(estadoSync),
      ),
      'errorSync': serializer.toJson<String?>(errorSync),
    };
  }

  Abono copyWith({
    String? id,
    String? creditoId,
    int? monto,
    String? formaPago,
    DateTime? fechaHora,
    String? numeroRecibo,
    Value<String?> observacion = const Value.absent(),
    Value<double?> latitud = const Value.absent(),
    Value<double?> longitud = const Value.absent(),
    bool? anulado,
    bool? local,
    EstadoSync? estadoSync,
    Value<String?> errorSync = const Value.absent(),
  }) => Abono(
    id: id ?? this.id,
    creditoId: creditoId ?? this.creditoId,
    monto: monto ?? this.monto,
    formaPago: formaPago ?? this.formaPago,
    fechaHora: fechaHora ?? this.fechaHora,
    numeroRecibo: numeroRecibo ?? this.numeroRecibo,
    observacion: observacion.present ? observacion.value : this.observacion,
    latitud: latitud.present ? latitud.value : this.latitud,
    longitud: longitud.present ? longitud.value : this.longitud,
    anulado: anulado ?? this.anulado,
    local: local ?? this.local,
    estadoSync: estadoSync ?? this.estadoSync,
    errorSync: errorSync.present ? errorSync.value : this.errorSync,
  );
  Abono copyWithCompanion(AbonosCompanion data) {
    return Abono(
      id: data.id.present ? data.id.value : this.id,
      creditoId: data.creditoId.present ? data.creditoId.value : this.creditoId,
      monto: data.monto.present ? data.monto.value : this.monto,
      formaPago: data.formaPago.present ? data.formaPago.value : this.formaPago,
      fechaHora: data.fechaHora.present ? data.fechaHora.value : this.fechaHora,
      numeroRecibo: data.numeroRecibo.present
          ? data.numeroRecibo.value
          : this.numeroRecibo,
      observacion: data.observacion.present
          ? data.observacion.value
          : this.observacion,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      anulado: data.anulado.present ? data.anulado.value : this.anulado,
      local: data.local.present ? data.local.value : this.local,
      estadoSync: data.estadoSync.present
          ? data.estadoSync.value
          : this.estadoSync,
      errorSync: data.errorSync.present ? data.errorSync.value : this.errorSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Abono(')
          ..write('id: $id, ')
          ..write('creditoId: $creditoId, ')
          ..write('monto: $monto, ')
          ..write('formaPago: $formaPago, ')
          ..write('fechaHora: $fechaHora, ')
          ..write('numeroRecibo: $numeroRecibo, ')
          ..write('observacion: $observacion, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('anulado: $anulado, ')
          ..write('local: $local, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('errorSync: $errorSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creditoId,
    monto,
    formaPago,
    fechaHora,
    numeroRecibo,
    observacion,
    latitud,
    longitud,
    anulado,
    local,
    estadoSync,
    errorSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Abono &&
          other.id == this.id &&
          other.creditoId == this.creditoId &&
          other.monto == this.monto &&
          other.formaPago == this.formaPago &&
          other.fechaHora == this.fechaHora &&
          other.numeroRecibo == this.numeroRecibo &&
          other.observacion == this.observacion &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.anulado == this.anulado &&
          other.local == this.local &&
          other.estadoSync == this.estadoSync &&
          other.errorSync == this.errorSync);
}

class AbonosCompanion extends UpdateCompanion<Abono> {
  final Value<String> id;
  final Value<String> creditoId;
  final Value<int> monto;
  final Value<String> formaPago;
  final Value<DateTime> fechaHora;
  final Value<String> numeroRecibo;
  final Value<String?> observacion;
  final Value<double?> latitud;
  final Value<double?> longitud;
  final Value<bool> anulado;
  final Value<bool> local;
  final Value<EstadoSync> estadoSync;
  final Value<String?> errorSync;
  final Value<int> rowid;
  const AbonosCompanion({
    this.id = const Value.absent(),
    this.creditoId = const Value.absent(),
    this.monto = const Value.absent(),
    this.formaPago = const Value.absent(),
    this.fechaHora = const Value.absent(),
    this.numeroRecibo = const Value.absent(),
    this.observacion = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.anulado = const Value.absent(),
    this.local = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.errorSync = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AbonosCompanion.insert({
    required String id,
    required String creditoId,
    required int monto,
    this.formaPago = const Value.absent(),
    required DateTime fechaHora,
    required String numeroRecibo,
    this.observacion = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.anulado = const Value.absent(),
    this.local = const Value.absent(),
    required EstadoSync estadoSync,
    this.errorSync = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creditoId = Value(creditoId),
       monto = Value(monto),
       fechaHora = Value(fechaHora),
       numeroRecibo = Value(numeroRecibo),
       estadoSync = Value(estadoSync);
  static Insertable<Abono> custom({
    Expression<String>? id,
    Expression<String>? creditoId,
    Expression<int>? monto,
    Expression<String>? formaPago,
    Expression<DateTime>? fechaHora,
    Expression<String>? numeroRecibo,
    Expression<String>? observacion,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<bool>? anulado,
    Expression<bool>? local,
    Expression<int>? estadoSync,
    Expression<String>? errorSync,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creditoId != null) 'credito_id': creditoId,
      if (monto != null) 'monto': monto,
      if (formaPago != null) 'forma_pago': formaPago,
      if (fechaHora != null) 'fecha_hora': fechaHora,
      if (numeroRecibo != null) 'numero_recibo': numeroRecibo,
      if (observacion != null) 'observacion': observacion,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (anulado != null) 'anulado': anulado,
      if (local != null) 'local': local,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (errorSync != null) 'error_sync': errorSync,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AbonosCompanion copyWith({
    Value<String>? id,
    Value<String>? creditoId,
    Value<int>? monto,
    Value<String>? formaPago,
    Value<DateTime>? fechaHora,
    Value<String>? numeroRecibo,
    Value<String?>? observacion,
    Value<double?>? latitud,
    Value<double?>? longitud,
    Value<bool>? anulado,
    Value<bool>? local,
    Value<EstadoSync>? estadoSync,
    Value<String?>? errorSync,
    Value<int>? rowid,
  }) {
    return AbonosCompanion(
      id: id ?? this.id,
      creditoId: creditoId ?? this.creditoId,
      monto: monto ?? this.monto,
      formaPago: formaPago ?? this.formaPago,
      fechaHora: fechaHora ?? this.fechaHora,
      numeroRecibo: numeroRecibo ?? this.numeroRecibo,
      observacion: observacion ?? this.observacion,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      anulado: anulado ?? this.anulado,
      local: local ?? this.local,
      estadoSync: estadoSync ?? this.estadoSync,
      errorSync: errorSync ?? this.errorSync,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creditoId.present) {
      map['credito_id'] = Variable<String>(creditoId.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>(monto.value);
    }
    if (formaPago.present) {
      map['forma_pago'] = Variable<String>(formaPago.value);
    }
    if (fechaHora.present) {
      map['fecha_hora'] = Variable<DateTime>(fechaHora.value);
    }
    if (numeroRecibo.present) {
      map['numero_recibo'] = Variable<String>(numeroRecibo.value);
    }
    if (observacion.present) {
      map['observacion'] = Variable<String>(observacion.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (anulado.present) {
      map['anulado'] = Variable<bool>(anulado.value);
    }
    if (local.present) {
      map['local'] = Variable<bool>(local.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<int>(
        $AbonosTable.$converterestadoSync.toSql(estadoSync.value),
      );
    }
    if (errorSync.present) {
      map['error_sync'] = Variable<String>(errorSync.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AbonosCompanion(')
          ..write('id: $id, ')
          ..write('creditoId: $creditoId, ')
          ..write('monto: $monto, ')
          ..write('formaPago: $formaPago, ')
          ..write('fechaHora: $fechaHora, ')
          ..write('numeroRecibo: $numeroRecibo, ')
          ..write('observacion: $observacion, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('anulado: $anulado, ')
          ..write('local: $local, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('errorSync: $errorSync, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitasTable extends Visitas with TableInfo<$VisitasTable, Visita> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditoIdMeta = const VerificationMeta(
    'creditoId',
  );
  @override
  late final GeneratedColumn<String> creditoId = GeneratedColumn<String>(
    'credito_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaHoraMeta = const VerificationMeta(
    'fechaHora',
  );
  @override
  late final GeneratedColumn<DateTime> fechaHora = GeneratedColumn<DateTime>(
    'fecha_hora',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultadoMeta = const VerificationMeta(
    'resultado',
  );
  @override
  late final GeneratedColumn<String> resultado = GeneratedColumn<String>(
    'resultado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaPromesaMeta = const VerificationMeta(
    'fechaPromesa',
  );
  @override
  late final GeneratedColumn<DateTime> fechaPromesa = GeneratedColumn<DateTime>(
    'fecha_promesa',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observacionMeta = const VerificationMeta(
    'observacion',
  );
  @override
  late final GeneratedColumn<String> observacion = GeneratedColumn<String>(
    'observacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _abonoIdMeta = const VerificationMeta(
    'abonoId',
  );
  @override
  late final GeneratedColumn<String> abonoId = GeneratedColumn<String>(
    'abono_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstadoSync, int> estadoSync =
      GeneratedColumn<int>(
        'estado_sync',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<EstadoSync>($VisitasTable.$converterestadoSync);
  static const VerificationMeta _errorSyncMeta = const VerificationMeta(
    'errorSync',
  );
  @override
  late final GeneratedColumn<String> errorSync = GeneratedColumn<String>(
    'error_sync',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clienteId,
    creditoId,
    fechaHora,
    resultado,
    fechaPromesa,
    observacion,
    latitud,
    longitud,
    abonoId,
    estadoSync,
    errorSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visitas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Visita> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('credito_id')) {
      context.handle(
        _creditoIdMeta,
        creditoId.isAcceptableOrUnknown(data['credito_id']!, _creditoIdMeta),
      );
    }
    if (data.containsKey('fecha_hora')) {
      context.handle(
        _fechaHoraMeta,
        fechaHora.isAcceptableOrUnknown(data['fecha_hora']!, _fechaHoraMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaHoraMeta);
    }
    if (data.containsKey('resultado')) {
      context.handle(
        _resultadoMeta,
        resultado.isAcceptableOrUnknown(data['resultado']!, _resultadoMeta),
      );
    } else if (isInserting) {
      context.missing(_resultadoMeta);
    }
    if (data.containsKey('fecha_promesa')) {
      context.handle(
        _fechaPromesaMeta,
        fechaPromesa.isAcceptableOrUnknown(
          data['fecha_promesa']!,
          _fechaPromesaMeta,
        ),
      );
    }
    if (data.containsKey('observacion')) {
      context.handle(
        _observacionMeta,
        observacion.isAcceptableOrUnknown(
          data['observacion']!,
          _observacionMeta,
        ),
      );
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    }
    if (data.containsKey('abono_id')) {
      context.handle(
        _abonoIdMeta,
        abonoId.isAcceptableOrUnknown(data['abono_id']!, _abonoIdMeta),
      );
    }
    if (data.containsKey('error_sync')) {
      context.handle(
        _errorSyncMeta,
        errorSync.isAcceptableOrUnknown(data['error_sync']!, _errorSyncMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Visita map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Visita(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cliente_id'],
      )!,
      creditoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}credito_id'],
      ),
      fechaHora: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_hora'],
      )!,
      resultado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resultado'],
      )!,
      fechaPromesa: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_promesa'],
      ),
      observacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observacion'],
      ),
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      ),
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      ),
      abonoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}abono_id'],
      ),
      estadoSync: $VisitasTable.$converterestadoSync.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}estado_sync'],
        )!,
      ),
      errorSync: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_sync'],
      ),
    );
  }

  @override
  $VisitasTable createAlias(String alias) {
    return $VisitasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EstadoSync, int, int> $converterestadoSync =
      const EnumIndexConverter<EstadoSync>(EstadoSync.values);
}

class Visita extends DataClass implements Insertable<Visita> {
  final String id;
  final String clienteId;
  final String? creditoId;
  final DateTime fechaHora;
  final String resultado;
  final DateTime? fechaPromesa;
  final String? observacion;
  final double? latitud;
  final double? longitud;
  final String? abonoId;
  final EstadoSync estadoSync;
  final String? errorSync;
  const Visita({
    required this.id,
    required this.clienteId,
    this.creditoId,
    required this.fechaHora,
    required this.resultado,
    this.fechaPromesa,
    this.observacion,
    this.latitud,
    this.longitud,
    this.abonoId,
    required this.estadoSync,
    this.errorSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['cliente_id'] = Variable<String>(clienteId);
    if (!nullToAbsent || creditoId != null) {
      map['credito_id'] = Variable<String>(creditoId);
    }
    map['fecha_hora'] = Variable<DateTime>(fechaHora);
    map['resultado'] = Variable<String>(resultado);
    if (!nullToAbsent || fechaPromesa != null) {
      map['fecha_promesa'] = Variable<DateTime>(fechaPromesa);
    }
    if (!nullToAbsent || observacion != null) {
      map['observacion'] = Variable<String>(observacion);
    }
    if (!nullToAbsent || latitud != null) {
      map['latitud'] = Variable<double>(latitud);
    }
    if (!nullToAbsent || longitud != null) {
      map['longitud'] = Variable<double>(longitud);
    }
    if (!nullToAbsent || abonoId != null) {
      map['abono_id'] = Variable<String>(abonoId);
    }
    {
      map['estado_sync'] = Variable<int>(
        $VisitasTable.$converterestadoSync.toSql(estadoSync),
      );
    }
    if (!nullToAbsent || errorSync != null) {
      map['error_sync'] = Variable<String>(errorSync);
    }
    return map;
  }

  VisitasCompanion toCompanion(bool nullToAbsent) {
    return VisitasCompanion(
      id: Value(id),
      clienteId: Value(clienteId),
      creditoId: creditoId == null && nullToAbsent
          ? const Value.absent()
          : Value(creditoId),
      fechaHora: Value(fechaHora),
      resultado: Value(resultado),
      fechaPromesa: fechaPromesa == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaPromesa),
      observacion: observacion == null && nullToAbsent
          ? const Value.absent()
          : Value(observacion),
      latitud: latitud == null && nullToAbsent
          ? const Value.absent()
          : Value(latitud),
      longitud: longitud == null && nullToAbsent
          ? const Value.absent()
          : Value(longitud),
      abonoId: abonoId == null && nullToAbsent
          ? const Value.absent()
          : Value(abonoId),
      estadoSync: Value(estadoSync),
      errorSync: errorSync == null && nullToAbsent
          ? const Value.absent()
          : Value(errorSync),
    );
  }

  factory Visita.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Visita(
      id: serializer.fromJson<String>(json['id']),
      clienteId: serializer.fromJson<String>(json['clienteId']),
      creditoId: serializer.fromJson<String?>(json['creditoId']),
      fechaHora: serializer.fromJson<DateTime>(json['fechaHora']),
      resultado: serializer.fromJson<String>(json['resultado']),
      fechaPromesa: serializer.fromJson<DateTime?>(json['fechaPromesa']),
      observacion: serializer.fromJson<String?>(json['observacion']),
      latitud: serializer.fromJson<double?>(json['latitud']),
      longitud: serializer.fromJson<double?>(json['longitud']),
      abonoId: serializer.fromJson<String?>(json['abonoId']),
      estadoSync: $VisitasTable.$converterestadoSync.fromJson(
        serializer.fromJson<int>(json['estadoSync']),
      ),
      errorSync: serializer.fromJson<String?>(json['errorSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'clienteId': serializer.toJson<String>(clienteId),
      'creditoId': serializer.toJson<String?>(creditoId),
      'fechaHora': serializer.toJson<DateTime>(fechaHora),
      'resultado': serializer.toJson<String>(resultado),
      'fechaPromesa': serializer.toJson<DateTime?>(fechaPromesa),
      'observacion': serializer.toJson<String?>(observacion),
      'latitud': serializer.toJson<double?>(latitud),
      'longitud': serializer.toJson<double?>(longitud),
      'abonoId': serializer.toJson<String?>(abonoId),
      'estadoSync': serializer.toJson<int>(
        $VisitasTable.$converterestadoSync.toJson(estadoSync),
      ),
      'errorSync': serializer.toJson<String?>(errorSync),
    };
  }

  Visita copyWith({
    String? id,
    String? clienteId,
    Value<String?> creditoId = const Value.absent(),
    DateTime? fechaHora,
    String? resultado,
    Value<DateTime?> fechaPromesa = const Value.absent(),
    Value<String?> observacion = const Value.absent(),
    Value<double?> latitud = const Value.absent(),
    Value<double?> longitud = const Value.absent(),
    Value<String?> abonoId = const Value.absent(),
    EstadoSync? estadoSync,
    Value<String?> errorSync = const Value.absent(),
  }) => Visita(
    id: id ?? this.id,
    clienteId: clienteId ?? this.clienteId,
    creditoId: creditoId.present ? creditoId.value : this.creditoId,
    fechaHora: fechaHora ?? this.fechaHora,
    resultado: resultado ?? this.resultado,
    fechaPromesa: fechaPromesa.present ? fechaPromesa.value : this.fechaPromesa,
    observacion: observacion.present ? observacion.value : this.observacion,
    latitud: latitud.present ? latitud.value : this.latitud,
    longitud: longitud.present ? longitud.value : this.longitud,
    abonoId: abonoId.present ? abonoId.value : this.abonoId,
    estadoSync: estadoSync ?? this.estadoSync,
    errorSync: errorSync.present ? errorSync.value : this.errorSync,
  );
  Visita copyWithCompanion(VisitasCompanion data) {
    return Visita(
      id: data.id.present ? data.id.value : this.id,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      creditoId: data.creditoId.present ? data.creditoId.value : this.creditoId,
      fechaHora: data.fechaHora.present ? data.fechaHora.value : this.fechaHora,
      resultado: data.resultado.present ? data.resultado.value : this.resultado,
      fechaPromesa: data.fechaPromesa.present
          ? data.fechaPromesa.value
          : this.fechaPromesa,
      observacion: data.observacion.present
          ? data.observacion.value
          : this.observacion,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      abonoId: data.abonoId.present ? data.abonoId.value : this.abonoId,
      estadoSync: data.estadoSync.present
          ? data.estadoSync.value
          : this.estadoSync,
      errorSync: data.errorSync.present ? data.errorSync.value : this.errorSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Visita(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('creditoId: $creditoId, ')
          ..write('fechaHora: $fechaHora, ')
          ..write('resultado: $resultado, ')
          ..write('fechaPromesa: $fechaPromesa, ')
          ..write('observacion: $observacion, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('abonoId: $abonoId, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('errorSync: $errorSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clienteId,
    creditoId,
    fechaHora,
    resultado,
    fechaPromesa,
    observacion,
    latitud,
    longitud,
    abonoId,
    estadoSync,
    errorSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Visita &&
          other.id == this.id &&
          other.clienteId == this.clienteId &&
          other.creditoId == this.creditoId &&
          other.fechaHora == this.fechaHora &&
          other.resultado == this.resultado &&
          other.fechaPromesa == this.fechaPromesa &&
          other.observacion == this.observacion &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.abonoId == this.abonoId &&
          other.estadoSync == this.estadoSync &&
          other.errorSync == this.errorSync);
}

class VisitasCompanion extends UpdateCompanion<Visita> {
  final Value<String> id;
  final Value<String> clienteId;
  final Value<String?> creditoId;
  final Value<DateTime> fechaHora;
  final Value<String> resultado;
  final Value<DateTime?> fechaPromesa;
  final Value<String?> observacion;
  final Value<double?> latitud;
  final Value<double?> longitud;
  final Value<String?> abonoId;
  final Value<EstadoSync> estadoSync;
  final Value<String?> errorSync;
  final Value<int> rowid;
  const VisitasCompanion({
    this.id = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.creditoId = const Value.absent(),
    this.fechaHora = const Value.absent(),
    this.resultado = const Value.absent(),
    this.fechaPromesa = const Value.absent(),
    this.observacion = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.abonoId = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.errorSync = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitasCompanion.insert({
    required String id,
    required String clienteId,
    this.creditoId = const Value.absent(),
    required DateTime fechaHora,
    required String resultado,
    this.fechaPromesa = const Value.absent(),
    this.observacion = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.abonoId = const Value.absent(),
    required EstadoSync estadoSync,
    this.errorSync = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       clienteId = Value(clienteId),
       fechaHora = Value(fechaHora),
       resultado = Value(resultado),
       estadoSync = Value(estadoSync);
  static Insertable<Visita> custom({
    Expression<String>? id,
    Expression<String>? clienteId,
    Expression<String>? creditoId,
    Expression<DateTime>? fechaHora,
    Expression<String>? resultado,
    Expression<DateTime>? fechaPromesa,
    Expression<String>? observacion,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<String>? abonoId,
    Expression<int>? estadoSync,
    Expression<String>? errorSync,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clienteId != null) 'cliente_id': clienteId,
      if (creditoId != null) 'credito_id': creditoId,
      if (fechaHora != null) 'fecha_hora': fechaHora,
      if (resultado != null) 'resultado': resultado,
      if (fechaPromesa != null) 'fecha_promesa': fechaPromesa,
      if (observacion != null) 'observacion': observacion,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (abonoId != null) 'abono_id': abonoId,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (errorSync != null) 'error_sync': errorSync,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitasCompanion copyWith({
    Value<String>? id,
    Value<String>? clienteId,
    Value<String?>? creditoId,
    Value<DateTime>? fechaHora,
    Value<String>? resultado,
    Value<DateTime?>? fechaPromesa,
    Value<String?>? observacion,
    Value<double?>? latitud,
    Value<double?>? longitud,
    Value<String?>? abonoId,
    Value<EstadoSync>? estadoSync,
    Value<String?>? errorSync,
    Value<int>? rowid,
  }) {
    return VisitasCompanion(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      creditoId: creditoId ?? this.creditoId,
      fechaHora: fechaHora ?? this.fechaHora,
      resultado: resultado ?? this.resultado,
      fechaPromesa: fechaPromesa ?? this.fechaPromesa,
      observacion: observacion ?? this.observacion,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      abonoId: abonoId ?? this.abonoId,
      estadoSync: estadoSync ?? this.estadoSync,
      errorSync: errorSync ?? this.errorSync,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (creditoId.present) {
      map['credito_id'] = Variable<String>(creditoId.value);
    }
    if (fechaHora.present) {
      map['fecha_hora'] = Variable<DateTime>(fechaHora.value);
    }
    if (resultado.present) {
      map['resultado'] = Variable<String>(resultado.value);
    }
    if (fechaPromesa.present) {
      map['fecha_promesa'] = Variable<DateTime>(fechaPromesa.value);
    }
    if (observacion.present) {
      map['observacion'] = Variable<String>(observacion.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (abonoId.present) {
      map['abono_id'] = Variable<String>(abonoId.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<int>(
        $VisitasTable.$converterestadoSync.toSql(estadoSync.value),
      );
    }
    if (errorSync.present) {
      map['error_sync'] = Variable<String>(errorSync.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitasCompanion(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('creditoId: $creditoId, ')
          ..write('fechaHora: $fechaHora, ')
          ..write('resultado: $resultado, ')
          ..write('fechaPromesa: $fechaPromesa, ')
          ..write('observacion: $observacion, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('abonoId: $abonoId, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('errorSync: $errorSync, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProblemasTable extends Problemas
    with TableInfo<$ProblemasTable, Problema> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProblemasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clienteIdMeta = const VerificationMeta(
    'clienteId',
  );
  @override
  late final GeneratedColumn<String> clienteId = GeneratedColumn<String>(
    'cliente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditoIdMeta = const VerificationMeta(
    'creditoId',
  );
  @override
  late final GeneratedColumn<String> creditoId = GeneratedColumn<String>(
    'credito_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descripcionMeta = const VerificationMeta(
    'descripcion',
  );
  @override
  late final GeneratedColumn<String> descripcion = GeneratedColumn<String>(
    'descripcion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaHoraMeta = const VerificationMeta(
    'fechaHora',
  );
  @override
  late final GeneratedColumn<DateTime> fechaHora = GeneratedColumn<DateTime>(
    'fecha_hora',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ABIERTO'),
  );
  static const VerificationMeta _resolucionMeta = const VerificationMeta(
    'resolucion',
  );
  @override
  late final GeneratedColumn<String> resolucion = GeneratedColumn<String>(
    'resolucion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstadoSync, int> estadoSync =
      GeneratedColumn<int>(
        'estado_sync',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<EstadoSync>($ProblemasTable.$converterestadoSync);
  static const VerificationMeta _errorSyncMeta = const VerificationMeta(
    'errorSync',
  );
  @override
  late final GeneratedColumn<String> errorSync = GeneratedColumn<String>(
    'error_sync',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clienteId,
    creditoId,
    tipo,
    descripcion,
    fechaHora,
    latitud,
    longitud,
    estado,
    resolucion,
    estadoSync,
    errorSync,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'problemas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Problema> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('cliente_id')) {
      context.handle(
        _clienteIdMeta,
        clienteId.isAcceptableOrUnknown(data['cliente_id']!, _clienteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clienteIdMeta);
    }
    if (data.containsKey('credito_id')) {
      context.handle(
        _creditoIdMeta,
        creditoId.isAcceptableOrUnknown(data['credito_id']!, _creditoIdMeta),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('descripcion')) {
      context.handle(
        _descripcionMeta,
        descripcion.isAcceptableOrUnknown(
          data['descripcion']!,
          _descripcionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descripcionMeta);
    }
    if (data.containsKey('fecha_hora')) {
      context.handle(
        _fechaHoraMeta,
        fechaHora.isAcceptableOrUnknown(data['fecha_hora']!, _fechaHoraMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaHoraMeta);
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('resolucion')) {
      context.handle(
        _resolucionMeta,
        resolucion.isAcceptableOrUnknown(data['resolucion']!, _resolucionMeta),
      );
    }
    if (data.containsKey('error_sync')) {
      context.handle(
        _errorSyncMeta,
        errorSync.isAcceptableOrUnknown(data['error_sync']!, _errorSyncMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Problema map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Problema(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      clienteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cliente_id'],
      )!,
      creditoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}credito_id'],
      ),
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      descripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion'],
      )!,
      fechaHora: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_hora'],
      )!,
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      ),
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      ),
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      resolucion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolucion'],
      ),
      estadoSync: $ProblemasTable.$converterestadoSync.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}estado_sync'],
        )!,
      ),
      errorSync: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_sync'],
      ),
    );
  }

  @override
  $ProblemasTable createAlias(String alias) {
    return $ProblemasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EstadoSync, int, int> $converterestadoSync =
      const EnumIndexConverter<EstadoSync>(EstadoSync.values);
}

class Problema extends DataClass implements Insertable<Problema> {
  final String id;
  final String clienteId;
  final String? creditoId;
  final String tipo;
  final String descripcion;
  final DateTime fechaHora;
  final double? latitud;
  final double? longitud;
  final String estado;
  final String? resolucion;
  final EstadoSync estadoSync;
  final String? errorSync;
  const Problema({
    required this.id,
    required this.clienteId,
    this.creditoId,
    required this.tipo,
    required this.descripcion,
    required this.fechaHora,
    this.latitud,
    this.longitud,
    required this.estado,
    this.resolucion,
    required this.estadoSync,
    this.errorSync,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['cliente_id'] = Variable<String>(clienteId);
    if (!nullToAbsent || creditoId != null) {
      map['credito_id'] = Variable<String>(creditoId);
    }
    map['tipo'] = Variable<String>(tipo);
    map['descripcion'] = Variable<String>(descripcion);
    map['fecha_hora'] = Variable<DateTime>(fechaHora);
    if (!nullToAbsent || latitud != null) {
      map['latitud'] = Variable<double>(latitud);
    }
    if (!nullToAbsent || longitud != null) {
      map['longitud'] = Variable<double>(longitud);
    }
    map['estado'] = Variable<String>(estado);
    if (!nullToAbsent || resolucion != null) {
      map['resolucion'] = Variable<String>(resolucion);
    }
    {
      map['estado_sync'] = Variable<int>(
        $ProblemasTable.$converterestadoSync.toSql(estadoSync),
      );
    }
    if (!nullToAbsent || errorSync != null) {
      map['error_sync'] = Variable<String>(errorSync);
    }
    return map;
  }

  ProblemasCompanion toCompanion(bool nullToAbsent) {
    return ProblemasCompanion(
      id: Value(id),
      clienteId: Value(clienteId),
      creditoId: creditoId == null && nullToAbsent
          ? const Value.absent()
          : Value(creditoId),
      tipo: Value(tipo),
      descripcion: Value(descripcion),
      fechaHora: Value(fechaHora),
      latitud: latitud == null && nullToAbsent
          ? const Value.absent()
          : Value(latitud),
      longitud: longitud == null && nullToAbsent
          ? const Value.absent()
          : Value(longitud),
      estado: Value(estado),
      resolucion: resolucion == null && nullToAbsent
          ? const Value.absent()
          : Value(resolucion),
      estadoSync: Value(estadoSync),
      errorSync: errorSync == null && nullToAbsent
          ? const Value.absent()
          : Value(errorSync),
    );
  }

  factory Problema.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Problema(
      id: serializer.fromJson<String>(json['id']),
      clienteId: serializer.fromJson<String>(json['clienteId']),
      creditoId: serializer.fromJson<String?>(json['creditoId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      descripcion: serializer.fromJson<String>(json['descripcion']),
      fechaHora: serializer.fromJson<DateTime>(json['fechaHora']),
      latitud: serializer.fromJson<double?>(json['latitud']),
      longitud: serializer.fromJson<double?>(json['longitud']),
      estado: serializer.fromJson<String>(json['estado']),
      resolucion: serializer.fromJson<String?>(json['resolucion']),
      estadoSync: $ProblemasTable.$converterestadoSync.fromJson(
        serializer.fromJson<int>(json['estadoSync']),
      ),
      errorSync: serializer.fromJson<String?>(json['errorSync']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'clienteId': serializer.toJson<String>(clienteId),
      'creditoId': serializer.toJson<String?>(creditoId),
      'tipo': serializer.toJson<String>(tipo),
      'descripcion': serializer.toJson<String>(descripcion),
      'fechaHora': serializer.toJson<DateTime>(fechaHora),
      'latitud': serializer.toJson<double?>(latitud),
      'longitud': serializer.toJson<double?>(longitud),
      'estado': serializer.toJson<String>(estado),
      'resolucion': serializer.toJson<String?>(resolucion),
      'estadoSync': serializer.toJson<int>(
        $ProblemasTable.$converterestadoSync.toJson(estadoSync),
      ),
      'errorSync': serializer.toJson<String?>(errorSync),
    };
  }

  Problema copyWith({
    String? id,
    String? clienteId,
    Value<String?> creditoId = const Value.absent(),
    String? tipo,
    String? descripcion,
    DateTime? fechaHora,
    Value<double?> latitud = const Value.absent(),
    Value<double?> longitud = const Value.absent(),
    String? estado,
    Value<String?> resolucion = const Value.absent(),
    EstadoSync? estadoSync,
    Value<String?> errorSync = const Value.absent(),
  }) => Problema(
    id: id ?? this.id,
    clienteId: clienteId ?? this.clienteId,
    creditoId: creditoId.present ? creditoId.value : this.creditoId,
    tipo: tipo ?? this.tipo,
    descripcion: descripcion ?? this.descripcion,
    fechaHora: fechaHora ?? this.fechaHora,
    latitud: latitud.present ? latitud.value : this.latitud,
    longitud: longitud.present ? longitud.value : this.longitud,
    estado: estado ?? this.estado,
    resolucion: resolucion.present ? resolucion.value : this.resolucion,
    estadoSync: estadoSync ?? this.estadoSync,
    errorSync: errorSync.present ? errorSync.value : this.errorSync,
  );
  Problema copyWithCompanion(ProblemasCompanion data) {
    return Problema(
      id: data.id.present ? data.id.value : this.id,
      clienteId: data.clienteId.present ? data.clienteId.value : this.clienteId,
      creditoId: data.creditoId.present ? data.creditoId.value : this.creditoId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      descripcion: data.descripcion.present
          ? data.descripcion.value
          : this.descripcion,
      fechaHora: data.fechaHora.present ? data.fechaHora.value : this.fechaHora,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      estado: data.estado.present ? data.estado.value : this.estado,
      resolucion: data.resolucion.present
          ? data.resolucion.value
          : this.resolucion,
      estadoSync: data.estadoSync.present
          ? data.estadoSync.value
          : this.estadoSync,
      errorSync: data.errorSync.present ? data.errorSync.value : this.errorSync,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Problema(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('creditoId: $creditoId, ')
          ..write('tipo: $tipo, ')
          ..write('descripcion: $descripcion, ')
          ..write('fechaHora: $fechaHora, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('estado: $estado, ')
          ..write('resolucion: $resolucion, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('errorSync: $errorSync')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    clienteId,
    creditoId,
    tipo,
    descripcion,
    fechaHora,
    latitud,
    longitud,
    estado,
    resolucion,
    estadoSync,
    errorSync,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Problema &&
          other.id == this.id &&
          other.clienteId == this.clienteId &&
          other.creditoId == this.creditoId &&
          other.tipo == this.tipo &&
          other.descripcion == this.descripcion &&
          other.fechaHora == this.fechaHora &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.estado == this.estado &&
          other.resolucion == this.resolucion &&
          other.estadoSync == this.estadoSync &&
          other.errorSync == this.errorSync);
}

class ProblemasCompanion extends UpdateCompanion<Problema> {
  final Value<String> id;
  final Value<String> clienteId;
  final Value<String?> creditoId;
  final Value<String> tipo;
  final Value<String> descripcion;
  final Value<DateTime> fechaHora;
  final Value<double?> latitud;
  final Value<double?> longitud;
  final Value<String> estado;
  final Value<String?> resolucion;
  final Value<EstadoSync> estadoSync;
  final Value<String?> errorSync;
  final Value<int> rowid;
  const ProblemasCompanion({
    this.id = const Value.absent(),
    this.clienteId = const Value.absent(),
    this.creditoId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.descripcion = const Value.absent(),
    this.fechaHora = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.estado = const Value.absent(),
    this.resolucion = const Value.absent(),
    this.estadoSync = const Value.absent(),
    this.errorSync = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProblemasCompanion.insert({
    required String id,
    required String clienteId,
    this.creditoId = const Value.absent(),
    required String tipo,
    required String descripcion,
    required DateTime fechaHora,
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.estado = const Value.absent(),
    this.resolucion = const Value.absent(),
    required EstadoSync estadoSync,
    this.errorSync = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       clienteId = Value(clienteId),
       tipo = Value(tipo),
       descripcion = Value(descripcion),
       fechaHora = Value(fechaHora),
       estadoSync = Value(estadoSync);
  static Insertable<Problema> custom({
    Expression<String>? id,
    Expression<String>? clienteId,
    Expression<String>? creditoId,
    Expression<String>? tipo,
    Expression<String>? descripcion,
    Expression<DateTime>? fechaHora,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<String>? estado,
    Expression<String>? resolucion,
    Expression<int>? estadoSync,
    Expression<String>? errorSync,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clienteId != null) 'cliente_id': clienteId,
      if (creditoId != null) 'credito_id': creditoId,
      if (tipo != null) 'tipo': tipo,
      if (descripcion != null) 'descripcion': descripcion,
      if (fechaHora != null) 'fecha_hora': fechaHora,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (estado != null) 'estado': estado,
      if (resolucion != null) 'resolucion': resolucion,
      if (estadoSync != null) 'estado_sync': estadoSync,
      if (errorSync != null) 'error_sync': errorSync,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProblemasCompanion copyWith({
    Value<String>? id,
    Value<String>? clienteId,
    Value<String?>? creditoId,
    Value<String>? tipo,
    Value<String>? descripcion,
    Value<DateTime>? fechaHora,
    Value<double?>? latitud,
    Value<double?>? longitud,
    Value<String>? estado,
    Value<String?>? resolucion,
    Value<EstadoSync>? estadoSync,
    Value<String?>? errorSync,
    Value<int>? rowid,
  }) {
    return ProblemasCompanion(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      creditoId: creditoId ?? this.creditoId,
      tipo: tipo ?? this.tipo,
      descripcion: descripcion ?? this.descripcion,
      fechaHora: fechaHora ?? this.fechaHora,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      estado: estado ?? this.estado,
      resolucion: resolucion ?? this.resolucion,
      estadoSync: estadoSync ?? this.estadoSync,
      errorSync: errorSync ?? this.errorSync,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (clienteId.present) {
      map['cliente_id'] = Variable<String>(clienteId.value);
    }
    if (creditoId.present) {
      map['credito_id'] = Variable<String>(creditoId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (descripcion.present) {
      map['descripcion'] = Variable<String>(descripcion.value);
    }
    if (fechaHora.present) {
      map['fecha_hora'] = Variable<DateTime>(fechaHora.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (resolucion.present) {
      map['resolucion'] = Variable<String>(resolucion.value);
    }
    if (estadoSync.present) {
      map['estado_sync'] = Variable<int>(
        $ProblemasTable.$converterestadoSync.toSql(estadoSync.value),
      );
    }
    if (errorSync.present) {
      map['error_sync'] = Variable<String>(errorSync.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProblemasCompanion(')
          ..write('id: $id, ')
          ..write('clienteId: $clienteId, ')
          ..write('creditoId: $creditoId, ')
          ..write('tipo: $tipo, ')
          ..write('descripcion: $descripcion, ')
          ..write('fechaHora: $fechaHora, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('estado: $estado, ')
          ..write('resolucion: $resolucion, ')
          ..write('estadoSync: $estadoSync, ')
          ..write('errorSync: $errorSync, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, Ajuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ajuste> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  Ajuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ajuste(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }
}

class Ajuste extends DataClass implements Insertable<Ajuste> {
  final String clave;
  final String valor;
  const Ajuste({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory Ajuste.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ajuste(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  Ajuste copyWith({String? clave, String? valor}) =>
      Ajuste(clave: clave ?? this.clave, valor: valor ?? this.valor);
  Ajuste copyWithCompanion(AjustesCompanion data) {
    return Ajuste(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ajuste(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ajuste &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<Ajuste> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<Ajuste> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? clave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseLocal extends GeneratedDatabase {
  _$BaseLocal(QueryExecutor e) : super(e);
  $BaseLocalManager get managers => $BaseLocalManager(this);
  late final $SectoresTable sectores = $SectoresTable(this);
  late final $ClientesTable clientes = $ClientesTable(this);
  late final $CreditosTable creditos = $CreditosTable(this);
  late final $CuotasTable cuotas = $CuotasTable(this);
  late final $AbonosTable abonos = $AbonosTable(this);
  late final $VisitasTable visitas = $VisitasTable(this);
  late final $ProblemasTable problemas = $ProblemasTable(this);
  late final $AjustesTable ajustes = $AjustesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sectores,
    clientes,
    creditos,
    cuotas,
    abonos,
    visitas,
    problemas,
    ajustes,
  ];
}

typedef $$SectoresTableCreateCompanionBuilder = SectoresCompanion Function({
  required String id,
  required String nombre,
  Value<int> orden,
  Value<int> rowid,
});
typedef $$SectoresTableUpdateCompanionBuilder = SectoresCompanion Function({
  Value<String> id,
  Value<String> nombre,
  Value<int> orden,
  Value<int> rowid,
});

class $$SectoresTableFilterComposer
    extends Composer<_$BaseLocal, $SectoresTable> {
  $$SectoresTableFilterComposer({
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

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SectoresTableOrderingComposer
    extends Composer<_$BaseLocal, $SectoresTable> {
  $$SectoresTableOrderingComposer({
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

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SectoresTableAnnotationComposer
    extends Composer<_$BaseLocal, $SectoresTable> {
  $$SectoresTableAnnotationComposer({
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

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);
}

class $$SectoresTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $SectoresTable,
          Sectore,
          $$SectoresTableFilterComposer,
          $$SectoresTableOrderingComposer,
          $$SectoresTableAnnotationComposer,
          $$SectoresTableCreateCompanionBuilder,
          $$SectoresTableUpdateCompanionBuilder,
          (Sectore, BaseReferences<_$BaseLocal, $SectoresTable, Sectore>),
          Sectore,
          PrefetchHooks Function()
        > {
  $$SectoresTableTableManager(_$BaseLocal db, $SectoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SectoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SectoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SectoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SectoresCompanion(
                id: id,
                nombre: nombre,
                orden: orden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SectoresCompanion.insert(
                id: id,
                nombre: nombre,
                orden: orden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SectoresTable, Sectore>(table),
                  BaseReferences<_$BaseLocal, $SectoresTable, Sectore>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SectoresTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $SectoresTable,
      Sectore,
      $$SectoresTableFilterComposer,
      $$SectoresTableOrderingComposer,
      $$SectoresTableAnnotationComposer,
      $$SectoresTableCreateCompanionBuilder,
      $$SectoresTableUpdateCompanionBuilder,
      (Sectore, BaseReferences<_$BaseLocal, $SectoresTable, Sectore>),
      Sectore,
      PrefetchHooks Function()
    >;
typedef $$ClientesTableCreateCompanionBuilder = ClientesCompanion Function({
  required String id,
  required String cedula,
  required String nombres,
  required String apellidos,
  Value<String?> telefono,
  required String direccion,
  Value<String?> referencia,
  required String sectorId,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<int> rowid,
});
typedef $$ClientesTableUpdateCompanionBuilder = ClientesCompanion Function({
  Value<String> id,
  Value<String> cedula,
  Value<String> nombres,
  Value<String> apellidos,
  Value<String?> telefono,
  Value<String> direccion,
  Value<String?> referencia,
  Value<String> sectorId,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<int> rowid,
});

class $$ClientesTableFilterComposer
    extends Composer<_$BaseLocal, $ClientesTable> {
  $$ClientesTableFilterComposer({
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

  ColumnFilters<String> get cedula => $composableBuilder(
    column: $table.cedula,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombres => $composableBuilder(
    column: $table.nombres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apellidos => $composableBuilder(
    column: $table.apellidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectorId => $composableBuilder(
    column: $table.sectorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClientesTableOrderingComposer
    extends Composer<_$BaseLocal, $ClientesTable> {
  $$ClientesTableOrderingComposer({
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

  ColumnOrderings<String> get cedula => $composableBuilder(
    column: $table.cedula,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombres => $composableBuilder(
    column: $table.nombres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apellidos => $composableBuilder(
    column: $table.apellidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectorId => $composableBuilder(
    column: $table.sectorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientesTableAnnotationComposer
    extends Composer<_$BaseLocal, $ClientesTable> {
  $$ClientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cedula =>
      $composableBuilder(column: $table.cedula, builder: (column) => column);

  GeneratedColumn<String> get nombres =>
      $composableBuilder(column: $table.nombres, builder: (column) => column);

  GeneratedColumn<String> get apellidos =>
      $composableBuilder(column: $table.apellidos, builder: (column) => column);

  GeneratedColumn<String> get telefono =>
      $composableBuilder(column: $table.telefono, builder: (column) => column);

  GeneratedColumn<String> get direccion =>
      $composableBuilder(column: $table.direccion, builder: (column) => column);

  GeneratedColumn<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sectorId =>
      $composableBuilder(column: $table.sectorId, builder: (column) => column);

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);
}

class $$ClientesTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $ClientesTable,
          Cliente,
          $$ClientesTableFilterComposer,
          $$ClientesTableOrderingComposer,
          $$ClientesTableAnnotationComposer,
          $$ClientesTableCreateCompanionBuilder,
          $$ClientesTableUpdateCompanionBuilder,
          (Cliente, BaseReferences<_$BaseLocal, $ClientesTable, Cliente>),
          Cliente,
          PrefetchHooks Function()
        > {
  $$ClientesTableTableManager(_$BaseLocal db, $ClientesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cedula = const Value.absent(),
                Value<String> nombres = const Value.absent(),
                Value<String> apellidos = const Value.absent(),
                Value<String?> telefono = const Value.absent(),
                Value<String> direccion = const Value.absent(),
                Value<String?> referencia = const Value.absent(),
                Value<String> sectorId = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientesCompanion(
                id: id,
                cedula: cedula,
                nombres: nombres,
                apellidos: apellidos,
                telefono: telefono,
                direccion: direccion,
                referencia: referencia,
                sectorId: sectorId,
                latitud: latitud,
                longitud: longitud,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cedula,
                required String nombres,
                required String apellidos,
                Value<String?> telefono = const Value.absent(),
                required String direccion,
                Value<String?> referencia = const Value.absent(),
                required String sectorId,
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientesCompanion.insert(
                id: id,
                cedula: cedula,
                nombres: nombres,
                apellidos: apellidos,
                telefono: telefono,
                direccion: direccion,
                referencia: referencia,
                sectorId: sectorId,
                latitud: latitud,
                longitud: longitud,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClientesTable, Cliente>(table),
                  BaseReferences<_$BaseLocal, $ClientesTable, Cliente>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClientesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $ClientesTable,
      Cliente,
      $$ClientesTableFilterComposer,
      $$ClientesTableOrderingComposer,
      $$ClientesTableAnnotationComposer,
      $$ClientesTableCreateCompanionBuilder,
      $$ClientesTableUpdateCompanionBuilder,
      (Cliente, BaseReferences<_$BaseLocal, $ClientesTable, Cliente>),
      Cliente,
      PrefetchHooks Function()
    >;
typedef $$CreditosTableCreateCompanionBuilder = CreditosCompanion Function({
  required String id,
  required int numero,
  required String clienteId,
  required String frecuencia,
  required int plazo,
  required int cuotaMensual,
  required int saldo,
  required String estado,
  required DateTime fechaCredito,
  required String articulos,
  Value<int> rowid,
});
typedef $$CreditosTableUpdateCompanionBuilder = CreditosCompanion Function({
  Value<String> id,
  Value<int> numero,
  Value<String> clienteId,
  Value<String> frecuencia,
  Value<int> plazo,
  Value<int> cuotaMensual,
  Value<int> saldo,
  Value<String> estado,
  Value<DateTime> fechaCredito,
  Value<String> articulos,
  Value<int> rowid,
});

class $$CreditosTableFilterComposer
    extends Composer<_$BaseLocal, $CreditosTable> {
  $$CreditosTableFilterComposer({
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

  ColumnFilters<int> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frecuencia => $composableBuilder(
    column: $table.frecuencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plazo => $composableBuilder(
    column: $table.plazo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cuotaMensual => $composableBuilder(
    column: $table.cuotaMensual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaCredito => $composableBuilder(
    column: $table.fechaCredito,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get articulos => $composableBuilder(
    column: $table.articulos,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CreditosTableOrderingComposer
    extends Composer<_$BaseLocal, $CreditosTable> {
  $$CreditosTableOrderingComposer({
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

  ColumnOrderings<int> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frecuencia => $composableBuilder(
    column: $table.frecuencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plazo => $composableBuilder(
    column: $table.plazo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cuotaMensual => $composableBuilder(
    column: $table.cuotaMensual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaCredito => $composableBuilder(
    column: $table.fechaCredito,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get articulos => $composableBuilder(
    column: $table.articulos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CreditosTableAnnotationComposer
    extends Composer<_$BaseLocal, $CreditosTable> {
  $$CreditosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<String> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<String> get frecuencia => $composableBuilder(
    column: $table.frecuencia,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plazo =>
      $composableBuilder(column: $table.plazo, builder: (column) => column);

  GeneratedColumn<int> get cuotaMensual => $composableBuilder(
    column: $table.cuotaMensual,
    builder: (column) => column,
  );

  GeneratedColumn<int> get saldo =>
      $composableBuilder(column: $table.saldo, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCredito => $composableBuilder(
    column: $table.fechaCredito,
    builder: (column) => column,
  );

  GeneratedColumn<String> get articulos =>
      $composableBuilder(column: $table.articulos, builder: (column) => column);
}

class $$CreditosTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $CreditosTable,
          Credito,
          $$CreditosTableFilterComposer,
          $$CreditosTableOrderingComposer,
          $$CreditosTableAnnotationComposer,
          $$CreditosTableCreateCompanionBuilder,
          $$CreditosTableUpdateCompanionBuilder,
          (Credito, BaseReferences<_$BaseLocal, $CreditosTable, Credito>),
          Credito,
          PrefetchHooks Function()
        > {
  $$CreditosTableTableManager(_$BaseLocal db, $CreditosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> numero = const Value.absent(),
                Value<String> clienteId = const Value.absent(),
                Value<String> frecuencia = const Value.absent(),
                Value<int> plazo = const Value.absent(),
                Value<int> cuotaMensual = const Value.absent(),
                Value<int> saldo = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<DateTime> fechaCredito = const Value.absent(),
                Value<String> articulos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CreditosCompanion(
                id: id,
                numero: numero,
                clienteId: clienteId,
                frecuencia: frecuencia,
                plazo: plazo,
                cuotaMensual: cuotaMensual,
                saldo: saldo,
                estado: estado,
                fechaCredito: fechaCredito,
                articulos: articulos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int numero,
                required String clienteId,
                required String frecuencia,
                required int plazo,
                required int cuotaMensual,
                required int saldo,
                required String estado,
                required DateTime fechaCredito,
                required String articulos,
                Value<int> rowid = const Value.absent(),
              }) => CreditosCompanion.insert(
                id: id,
                numero: numero,
                clienteId: clienteId,
                frecuencia: frecuencia,
                plazo: plazo,
                cuotaMensual: cuotaMensual,
                saldo: saldo,
                estado: estado,
                fechaCredito: fechaCredito,
                articulos: articulos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditosTable, Credito>(table),
                  BaseReferences<_$BaseLocal, $CreditosTable, Credito>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CreditosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $CreditosTable,
      Credito,
      $$CreditosTableFilterComposer,
      $$CreditosTableOrderingComposer,
      $$CreditosTableAnnotationComposer,
      $$CreditosTableCreateCompanionBuilder,
      $$CreditosTableUpdateCompanionBuilder,
      (Credito, BaseReferences<_$BaseLocal, $CreditosTable, Credito>),
      Credito,
      PrefetchHooks Function()
    >;
typedef $$CuotasTableCreateCompanionBuilder = CuotasCompanion Function({
  required String id,
  required String creditoId,
  required int numero,
  required DateTime vence,
  required int valor,
  required int pagado,
  Value<int> rowid,
});
typedef $$CuotasTableUpdateCompanionBuilder = CuotasCompanion Function({
  Value<String> id,
  Value<String> creditoId,
  Value<int> numero,
  Value<DateTime> vence,
  Value<int> valor,
  Value<int> pagado,
  Value<int> rowid,
});

class $$CuotasTableFilterComposer extends Composer<_$BaseLocal, $CuotasTable> {
  $$CuotasTableFilterComposer({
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

  ColumnFilters<String> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get vence => $composableBuilder(
    column: $table.vence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pagado => $composableBuilder(
    column: $table.pagado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CuotasTableOrderingComposer
    extends Composer<_$BaseLocal, $CuotasTable> {
  $$CuotasTableOrderingComposer({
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

  ColumnOrderings<String> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get vence => $composableBuilder(
    column: $table.vence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pagado => $composableBuilder(
    column: $table.pagado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CuotasTableAnnotationComposer
    extends Composer<_$BaseLocal, $CuotasTable> {
  $$CuotasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get creditoId =>
      $composableBuilder(column: $table.creditoId, builder: (column) => column);

  GeneratedColumn<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<DateTime> get vence =>
      $composableBuilder(column: $table.vence, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<int> get pagado =>
      $composableBuilder(column: $table.pagado, builder: (column) => column);
}

class $$CuotasTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $CuotasTable,
          Cuota,
          $$CuotasTableFilterComposer,
          $$CuotasTableOrderingComposer,
          $$CuotasTableAnnotationComposer,
          $$CuotasTableCreateCompanionBuilder,
          $$CuotasTableUpdateCompanionBuilder,
          (Cuota, BaseReferences<_$BaseLocal, $CuotasTable, Cuota>),
          Cuota,
          PrefetchHooks Function()
        > {
  $$CuotasTableTableManager(_$BaseLocal db, $CuotasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CuotasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CuotasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CuotasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> creditoId = const Value.absent(),
                Value<int> numero = const Value.absent(),
                Value<DateTime> vence = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<int> pagado = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuotasCompanion(
                id: id,
                creditoId: creditoId,
                numero: numero,
                vence: vence,
                valor: valor,
                pagado: pagado,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String creditoId,
                required int numero,
                required DateTime vence,
                required int valor,
                required int pagado,
                Value<int> rowid = const Value.absent(),
              }) => CuotasCompanion.insert(
                id: id,
                creditoId: creditoId,
                numero: numero,
                vence: vence,
                valor: valor,
                pagado: pagado,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CuotasTable, Cuota>(table),
                  BaseReferences<_$BaseLocal, $CuotasTable, Cuota>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CuotasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $CuotasTable,
      Cuota,
      $$CuotasTableFilterComposer,
      $$CuotasTableOrderingComposer,
      $$CuotasTableAnnotationComposer,
      $$CuotasTableCreateCompanionBuilder,
      $$CuotasTableUpdateCompanionBuilder,
      (Cuota, BaseReferences<_$BaseLocal, $CuotasTable, Cuota>),
      Cuota,
      PrefetchHooks Function()
    >;
typedef $$AbonosTableCreateCompanionBuilder = AbonosCompanion Function({
  required String id,
  required String creditoId,
  required int monto,
  Value<String> formaPago,
  required DateTime fechaHora,
  required String numeroRecibo,
  Value<String?> observacion,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<bool> anulado,
  Value<bool> local,
  required EstadoSync estadoSync,
  Value<String?> errorSync,
  Value<int> rowid,
});
typedef $$AbonosTableUpdateCompanionBuilder = AbonosCompanion Function({
  Value<String> id,
  Value<String> creditoId,
  Value<int> monto,
  Value<String> formaPago,
  Value<DateTime> fechaHora,
  Value<String> numeroRecibo,
  Value<String?> observacion,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<bool> anulado,
  Value<bool> local,
  Value<EstadoSync> estadoSync,
  Value<String?> errorSync,
  Value<int> rowid,
});

class $$AbonosTableFilterComposer extends Composer<_$BaseLocal, $AbonosTable> {
  $$AbonosTableFilterComposer({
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

  ColumnFilters<String> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formaPago => $composableBuilder(
    column: $table.formaPago,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaHora => $composableBuilder(
    column: $table.fechaHora,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroRecibo => $composableBuilder(
    column: $table.numeroRecibo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get anulado => $composableBuilder(
    column: $table.anulado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get local => $composableBuilder(
    column: $table.local,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoSync, EstadoSync, int> get estadoSync =>
      $composableBuilder(
        column: $table.estadoSync,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get errorSync => $composableBuilder(
    column: $table.errorSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AbonosTableOrderingComposer
    extends Composer<_$BaseLocal, $AbonosTable> {
  $$AbonosTableOrderingComposer({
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

  ColumnOrderings<String> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formaPago => $composableBuilder(
    column: $table.formaPago,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaHora => $composableBuilder(
    column: $table.fechaHora,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroRecibo => $composableBuilder(
    column: $table.numeroRecibo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get anulado => $composableBuilder(
    column: $table.anulado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get local => $composableBuilder(
    column: $table.local,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorSync => $composableBuilder(
    column: $table.errorSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AbonosTableAnnotationComposer
    extends Composer<_$BaseLocal, $AbonosTable> {
  $$AbonosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get creditoId =>
      $composableBuilder(column: $table.creditoId, builder: (column) => column);

  GeneratedColumn<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<String> get formaPago =>
      $composableBuilder(column: $table.formaPago, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaHora =>
      $composableBuilder(column: $table.fechaHora, builder: (column) => column);

  GeneratedColumn<String> get numeroRecibo => $composableBuilder(
    column: $table.numeroRecibo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<bool> get anulado =>
      $composableBuilder(column: $table.anulado, builder: (column) => column);

  GeneratedColumn<bool> get local =>
      $composableBuilder(column: $table.local, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstadoSync, int> get estadoSync =>
      $composableBuilder(
        column: $table.estadoSync,
        builder: (column) => column,
      );

  GeneratedColumn<String> get errorSync =>
      $composableBuilder(column: $table.errorSync, builder: (column) => column);
}

class $$AbonosTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $AbonosTable,
          Abono,
          $$AbonosTableFilterComposer,
          $$AbonosTableOrderingComposer,
          $$AbonosTableAnnotationComposer,
          $$AbonosTableCreateCompanionBuilder,
          $$AbonosTableUpdateCompanionBuilder,
          (Abono, BaseReferences<_$BaseLocal, $AbonosTable, Abono>),
          Abono,
          PrefetchHooks Function()
        > {
  $$AbonosTableTableManager(_$BaseLocal db, $AbonosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AbonosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AbonosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AbonosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> creditoId = const Value.absent(),
                Value<int> monto = const Value.absent(),
                Value<String> formaPago = const Value.absent(),
                Value<DateTime> fechaHora = const Value.absent(),
                Value<String> numeroRecibo = const Value.absent(),
                Value<String?> observacion = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<bool> anulado = const Value.absent(),
                Value<bool> local = const Value.absent(),
                Value<EstadoSync> estadoSync = const Value.absent(),
                Value<String?> errorSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AbonosCompanion(
                id: id,
                creditoId: creditoId,
                monto: monto,
                formaPago: formaPago,
                fechaHora: fechaHora,
                numeroRecibo: numeroRecibo,
                observacion: observacion,
                latitud: latitud,
                longitud: longitud,
                anulado: anulado,
                local: local,
                estadoSync: estadoSync,
                errorSync: errorSync,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String creditoId,
                required int monto,
                Value<String> formaPago = const Value.absent(),
                required DateTime fechaHora,
                required String numeroRecibo,
                Value<String?> observacion = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<bool> anulado = const Value.absent(),
                Value<bool> local = const Value.absent(),
                required EstadoSync estadoSync,
                Value<String?> errorSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AbonosCompanion.insert(
                id: id,
                creditoId: creditoId,
                monto: monto,
                formaPago: formaPago,
                fechaHora: fechaHora,
                numeroRecibo: numeroRecibo,
                observacion: observacion,
                latitud: latitud,
                longitud: longitud,
                anulado: anulado,
                local: local,
                estadoSync: estadoSync,
                errorSync: errorSync,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AbonosTable, Abono>(table),
                  BaseReferences<_$BaseLocal, $AbonosTable, Abono>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AbonosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $AbonosTable,
      Abono,
      $$AbonosTableFilterComposer,
      $$AbonosTableOrderingComposer,
      $$AbonosTableAnnotationComposer,
      $$AbonosTableCreateCompanionBuilder,
      $$AbonosTableUpdateCompanionBuilder,
      (Abono, BaseReferences<_$BaseLocal, $AbonosTable, Abono>),
      Abono,
      PrefetchHooks Function()
    >;
typedef $$VisitasTableCreateCompanionBuilder = VisitasCompanion Function({
  required String id,
  required String clienteId,
  Value<String?> creditoId,
  required DateTime fechaHora,
  required String resultado,
  Value<DateTime?> fechaPromesa,
  Value<String?> observacion,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<String?> abonoId,
  required EstadoSync estadoSync,
  Value<String?> errorSync,
  Value<int> rowid,
});
typedef $$VisitasTableUpdateCompanionBuilder = VisitasCompanion Function({
  Value<String> id,
  Value<String> clienteId,
  Value<String?> creditoId,
  Value<DateTime> fechaHora,
  Value<String> resultado,
  Value<DateTime?> fechaPromesa,
  Value<String?> observacion,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<String?> abonoId,
  Value<EstadoSync> estadoSync,
  Value<String?> errorSync,
  Value<int> rowid,
});

class $$VisitasTableFilterComposer
    extends Composer<_$BaseLocal, $VisitasTable> {
  $$VisitasTableFilterComposer({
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

  ColumnFilters<String> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaHora => $composableBuilder(
    column: $table.fechaHora,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultado => $composableBuilder(
    column: $table.resultado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaPromesa => $composableBuilder(
    column: $table.fechaPromesa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get abonoId => $composableBuilder(
    column: $table.abonoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoSync, EstadoSync, int> get estadoSync =>
      $composableBuilder(
        column: $table.estadoSync,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get errorSync => $composableBuilder(
    column: $table.errorSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VisitasTableOrderingComposer
    extends Composer<_$BaseLocal, $VisitasTable> {
  $$VisitasTableOrderingComposer({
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

  ColumnOrderings<String> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaHora => $composableBuilder(
    column: $table.fechaHora,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultado => $composableBuilder(
    column: $table.resultado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaPromesa => $composableBuilder(
    column: $table.fechaPromesa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get abonoId => $composableBuilder(
    column: $table.abonoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorSync => $composableBuilder(
    column: $table.errorSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisitasTableAnnotationComposer
    extends Composer<_$BaseLocal, $VisitasTable> {
  $$VisitasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<String> get creditoId =>
      $composableBuilder(column: $table.creditoId, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaHora =>
      $composableBuilder(column: $table.fechaHora, builder: (column) => column);

  GeneratedColumn<String> get resultado =>
      $composableBuilder(column: $table.resultado, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaPromesa => $composableBuilder(
    column: $table.fechaPromesa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observacion => $composableBuilder(
    column: $table.observacion,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<String> get abonoId =>
      $composableBuilder(column: $table.abonoId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstadoSync, int> get estadoSync =>
      $composableBuilder(
        column: $table.estadoSync,
        builder: (column) => column,
      );

  GeneratedColumn<String> get errorSync =>
      $composableBuilder(column: $table.errorSync, builder: (column) => column);
}

class $$VisitasTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $VisitasTable,
          Visita,
          $$VisitasTableFilterComposer,
          $$VisitasTableOrderingComposer,
          $$VisitasTableAnnotationComposer,
          $$VisitasTableCreateCompanionBuilder,
          $$VisitasTableUpdateCompanionBuilder,
          (Visita, BaseReferences<_$BaseLocal, $VisitasTable, Visita>),
          Visita,
          PrefetchHooks Function()
        > {
  $$VisitasTableTableManager(_$BaseLocal db, $VisitasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> clienteId = const Value.absent(),
                Value<String?> creditoId = const Value.absent(),
                Value<DateTime> fechaHora = const Value.absent(),
                Value<String> resultado = const Value.absent(),
                Value<DateTime?> fechaPromesa = const Value.absent(),
                Value<String?> observacion = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<String?> abonoId = const Value.absent(),
                Value<EstadoSync> estadoSync = const Value.absent(),
                Value<String?> errorSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitasCompanion(
                id: id,
                clienteId: clienteId,
                creditoId: creditoId,
                fechaHora: fechaHora,
                resultado: resultado,
                fechaPromesa: fechaPromesa,
                observacion: observacion,
                latitud: latitud,
                longitud: longitud,
                abonoId: abonoId,
                estadoSync: estadoSync,
                errorSync: errorSync,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String clienteId,
                Value<String?> creditoId = const Value.absent(),
                required DateTime fechaHora,
                required String resultado,
                Value<DateTime?> fechaPromesa = const Value.absent(),
                Value<String?> observacion = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<String?> abonoId = const Value.absent(),
                required EstadoSync estadoSync,
                Value<String?> errorSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitasCompanion.insert(
                id: id,
                clienteId: clienteId,
                creditoId: creditoId,
                fechaHora: fechaHora,
                resultado: resultado,
                fechaPromesa: fechaPromesa,
                observacion: observacion,
                latitud: latitud,
                longitud: longitud,
                abonoId: abonoId,
                estadoSync: estadoSync,
                errorSync: errorSync,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VisitasTable, Visita>(table),
                  BaseReferences<_$BaseLocal, $VisitasTable, Visita>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VisitasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $VisitasTable,
      Visita,
      $$VisitasTableFilterComposer,
      $$VisitasTableOrderingComposer,
      $$VisitasTableAnnotationComposer,
      $$VisitasTableCreateCompanionBuilder,
      $$VisitasTableUpdateCompanionBuilder,
      (Visita, BaseReferences<_$BaseLocal, $VisitasTable, Visita>),
      Visita,
      PrefetchHooks Function()
    >;
typedef $$ProblemasTableCreateCompanionBuilder = ProblemasCompanion Function({
  required String id,
  required String clienteId,
  Value<String?> creditoId,
  required String tipo,
  required String descripcion,
  required DateTime fechaHora,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<String> estado,
  Value<String?> resolucion,
  required EstadoSync estadoSync,
  Value<String?> errorSync,
  Value<int> rowid,
});
typedef $$ProblemasTableUpdateCompanionBuilder = ProblemasCompanion Function({
  Value<String> id,
  Value<String> clienteId,
  Value<String?> creditoId,
  Value<String> tipo,
  Value<String> descripcion,
  Value<DateTime> fechaHora,
  Value<double?> latitud,
  Value<double?> longitud,
  Value<String> estado,
  Value<String?> resolucion,
  Value<EstadoSync> estadoSync,
  Value<String?> errorSync,
  Value<int> rowid,
});

class $$ProblemasTableFilterComposer
    extends Composer<_$BaseLocal, $ProblemasTable> {
  $$ProblemasTableFilterComposer({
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

  ColumnFilters<String> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaHora => $composableBuilder(
    column: $table.fechaHora,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolucion => $composableBuilder(
    column: $table.resolucion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoSync, EstadoSync, int> get estadoSync =>
      $composableBuilder(
        column: $table.estadoSync,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get errorSync => $composableBuilder(
    column: $table.errorSync,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProblemasTableOrderingComposer
    extends Composer<_$BaseLocal, $ProblemasTable> {
  $$ProblemasTableOrderingComposer({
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

  ColumnOrderings<String> get clienteId => $composableBuilder(
    column: $table.clienteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creditoId => $composableBuilder(
    column: $table.creditoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaHora => $composableBuilder(
    column: $table.fechaHora,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolucion => $composableBuilder(
    column: $table.resolucion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estadoSync => $composableBuilder(
    column: $table.estadoSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorSync => $composableBuilder(
    column: $table.errorSync,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProblemasTableAnnotationComposer
    extends Composer<_$BaseLocal, $ProblemasTable> {
  $$ProblemasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clienteId =>
      $composableBuilder(column: $table.clienteId, builder: (column) => column);

  GeneratedColumn<String> get creditoId =>
      $composableBuilder(column: $table.creditoId, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaHora =>
      $composableBuilder(column: $table.fechaHora, builder: (column) => column);

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get resolucion => $composableBuilder(
    column: $table.resolucion,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EstadoSync, int> get estadoSync =>
      $composableBuilder(
        column: $table.estadoSync,
        builder: (column) => column,
      );

  GeneratedColumn<String> get errorSync =>
      $composableBuilder(column: $table.errorSync, builder: (column) => column);
}

class $$ProblemasTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $ProblemasTable,
          Problema,
          $$ProblemasTableFilterComposer,
          $$ProblemasTableOrderingComposer,
          $$ProblemasTableAnnotationComposer,
          $$ProblemasTableCreateCompanionBuilder,
          $$ProblemasTableUpdateCompanionBuilder,
          (Problema, BaseReferences<_$BaseLocal, $ProblemasTable, Problema>),
          Problema,
          PrefetchHooks Function()
        > {
  $$ProblemasTableTableManager(_$BaseLocal db, $ProblemasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProblemasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProblemasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProblemasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> clienteId = const Value.absent(),
                Value<String?> creditoId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> descripcion = const Value.absent(),
                Value<DateTime> fechaHora = const Value.absent(),
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String?> resolucion = const Value.absent(),
                Value<EstadoSync> estadoSync = const Value.absent(),
                Value<String?> errorSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProblemasCompanion(
                id: id,
                clienteId: clienteId,
                creditoId: creditoId,
                tipo: tipo,
                descripcion: descripcion,
                fechaHora: fechaHora,
                latitud: latitud,
                longitud: longitud,
                estado: estado,
                resolucion: resolucion,
                estadoSync: estadoSync,
                errorSync: errorSync,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String clienteId,
                Value<String?> creditoId = const Value.absent(),
                required String tipo,
                required String descripcion,
                required DateTime fechaHora,
                Value<double?> latitud = const Value.absent(),
                Value<double?> longitud = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String?> resolucion = const Value.absent(),
                required EstadoSync estadoSync,
                Value<String?> errorSync = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProblemasCompanion.insert(
                id: id,
                clienteId: clienteId,
                creditoId: creditoId,
                tipo: tipo,
                descripcion: descripcion,
                fechaHora: fechaHora,
                latitud: latitud,
                longitud: longitud,
                estado: estado,
                resolucion: resolucion,
                estadoSync: estadoSync,
                errorSync: errorSync,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProblemasTable, Problema>(table),
                  BaseReferences<_$BaseLocal, $ProblemasTable, Problema>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProblemasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $ProblemasTable,
      Problema,
      $$ProblemasTableFilterComposer,
      $$ProblemasTableOrderingComposer,
      $$ProblemasTableAnnotationComposer,
      $$ProblemasTableCreateCompanionBuilder,
      $$ProblemasTableUpdateCompanionBuilder,
      (Problema, BaseReferences<_$BaseLocal, $ProblemasTable, Problema>),
      Problema,
      PrefetchHooks Function()
    >;
typedef $$AjustesTableCreateCompanionBuilder = AjustesCompanion Function({
  required String clave,
  required String valor,
  Value<int> rowid,
});
typedef $$AjustesTableUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> clave,
  Value<String> valor,
  Value<int> rowid,
});

class $$AjustesTableFilterComposer
    extends Composer<_$BaseLocal, $AjustesTable> {
  $$AjustesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesTableOrderingComposer
    extends Composer<_$BaseLocal, $AjustesTable> {
  $$AjustesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesTableAnnotationComposer
    extends Composer<_$BaseLocal, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $AjustesTable,
          Ajuste,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (Ajuste, BaseReferences<_$BaseLocal, $AjustesTable, Ajuste>),
          Ajuste,
          PrefetchHooks Function()
        > {
  $$AjustesTableTableManager(_$BaseLocal db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String clave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesTable, Ajuste>(table),
                  BaseReferences<_$BaseLocal, $AjustesTable, Ajuste>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $AjustesTable,
      Ajuste,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (Ajuste, BaseReferences<_$BaseLocal, $AjustesTable, Ajuste>),
      Ajuste,
      PrefetchHooks Function()
    >;

class $BaseLocalManager {
  final _$BaseLocal _db;
  $BaseLocalManager(this._db);
  $$SectoresTableTableManager get sectores =>
      $$SectoresTableTableManager(_db, _db.sectores);
  $$ClientesTableTableManager get clientes =>
      $$ClientesTableTableManager(_db, _db.clientes);
  $$CreditosTableTableManager get creditos =>
      $$CreditosTableTableManager(_db, _db.creditos);
  $$CuotasTableTableManager get cuotas =>
      $$CuotasTableTableManager(_db, _db.cuotas);
  $$AbonosTableTableManager get abonos =>
      $$AbonosTableTableManager(_db, _db.abonos);
  $$VisitasTableTableManager get visitas =>
      $$VisitasTableTableManager(_db, _db.visitas);
  $$ProblemasTableTableManager get problemas =>
      $$ProblemasTableTableManager(_db, _db.problemas);
  $$AjustesTableTableManager get ajustes =>
      $$AjustesTableTableManager(_db, _db.ajustes);
}
