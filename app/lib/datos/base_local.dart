import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'base_local.g.dart';

/// Estado de sincronización de lo que se crea en el teléfono.
enum EstadoSync { pendiente, sincronizado, rechazado }

class Sectores extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  IntColumn get orden => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
}

class Clientes extends Table {
  TextColumn get id => text()();
  TextColumn get cedula => text()();
  TextColumn get nombres => text()();
  TextColumn get apellidos => text()();
  TextColumn get telefono => text().nullable()();
  TextColumn get direccion => text()();
  TextColumn get referencia => text().nullable()();
  TextColumn get sectorId => text()();
  RealColumn get latitud => real().nullable()();
  RealColumn get longitud => real().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Montos en centavos.
class Creditos extends Table {
  TextColumn get id => text()();
  IntColumn get numero => integer()();
  TextColumn get clienteId => text()();
  TextColumn get frecuencia => text()();
  IntColumn get plazo => integer()();
  IntColumn get cuotaMensual => integer()();
  IntColumn get saldo => integer()();
  TextColumn get estado => text()();
  DateTimeColumn get fechaCredito => dateTime()();
  /// Artículos como texto: "Refrigeradora Indurama RI-480 (serie X)"
  TextColumn get articulos => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class Cuotas extends Table {
  TextColumn get id => text()();
  TextColumn get creditoId => text()();
  IntColumn get numero => integer()();
  DateTimeColumn get vence => dateTime()();
  IntColumn get valor => integer()();
  IntColumn get pagado => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

class Abonos extends Table {
  TextColumn get id => text()();
  TextColumn get creditoId => text()();
  IntColumn get monto => integer()();
  TextColumn get formaPago => text().withDefault(const Constant('EFECTIVO'))();
  DateTimeColumn get fechaHora => dateTime()();
  TextColumn get numeroRecibo => text()();
  TextColumn get observacion => text().nullable()();
  RealColumn get latitud => real().nullable()();
  RealColumn get longitud => real().nullable()();
  BoolColumn get anulado => boolean().withDefault(const Constant(false))();
  /// true si lo registró este teléfono
  BoolColumn get local => boolean().withDefault(const Constant(false))();
  IntColumn get estadoSync => intEnum<EstadoSync>()();
  TextColumn get errorSync => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class Visitas extends Table {
  TextColumn get id => text()();
  TextColumn get clienteId => text()();
  TextColumn get creditoId => text().nullable()();
  DateTimeColumn get fechaHora => dateTime()();
  TextColumn get resultado => text()();
  DateTimeColumn get fechaPromesa => dateTime().nullable()();
  TextColumn get observacion => text().nullable()();
  RealColumn get latitud => real().nullable()();
  RealColumn get longitud => real().nullable()();
  TextColumn get abonoId => text().nullable()();
  IntColumn get estadoSync => intEnum<EstadoSync>()();
  TextColumn get errorSync => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Problema reportado por el cobrador. `estado` y `resolucion` los pone el supervisor en el servidor.
class Problemas extends Table {
  TextColumn get id => text()();
  TextColumn get clienteId => text()();
  TextColumn get creditoId => text().nullable()();
  TextColumn get tipo => text()();
  TextColumn get descripcion => text()();
  DateTimeColumn get fechaHora => dateTime()();
  RealColumn get latitud => real().nullable()();
  RealColumn get longitud => real().nullable()();
  TextColumn get estado => text().withDefault(const Constant('ABIERTO'))();
  TextColumn get resolucion => text().nullable()();
  IntColumn get estadoSync => intEnum<EstadoSync>()();
  TextColumn get errorSync => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Valores sueltos: hora de la última bajada, prefijo y correlativo de recibos, días de la ruta.
class Ajustes extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();
  @override
  Set<Column> get primaryKey => {clave};
}

@DriftDatabase(tables: [Sectores, Clientes, Creditos, Cuotas, Abonos, Visitas, Problemas, Ajustes])
class BaseLocal extends _$BaseLocal {
  BaseLocal(super.e);

  /// Abre la base cifrada en el teléfono. La clave vive en el almacén seguro de Android.
  static Future<BaseLocal> abrir(String clave) async {
    final dir = await getApplicationDocumentsDirectory();
    final archivo = File(p.join(dir.path, 'gd_cobro.sqlite'));
    final escapada = clave.replaceAll("'", "''");
    return BaseLocal(NativeDatabase.createInBackground(
      archivo,
      setup: (db) => db.execute("PRAGMA key = '$escapada'"),
    ));
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, desde, _) async {
          if (desde < 2) await m.createTable(problemas);
        },
      );

  Future<String?> ajuste(String clave) async =>
      (await (select(ajustes)..where((a) => a.clave.equals(clave))).getSingleOrNull())?.valor;

  Future<void> guardarAjuste(String clave, String valor) =>
      into(ajustes).insertOnConflictUpdate(AjustesCompanion.insert(clave: clave, valor: valor));

  /// Borra todo (al cerrar sesión).
  Future<void> vaciar() => transaction(() async {
        for (final t in allTables) {
          await delete(t).go();
        }
      });
}
