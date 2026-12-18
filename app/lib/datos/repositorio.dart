import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../dominio/reglas.dart';
import 'base_local.dart';

const _uuid = Uuid();

/// Un crédito con todo lo que la app necesita mostrar.
class CreditoVista {
  CreditoVista({required this.credito, required this.cliente, required this.sector, required this.cuotas, required this.abonos});
  final Credito credito;
  final Cliente cliente;
  final Sectore? sector;
  final List<Cuota> cuotas;
  final List<Abono> abonos;

  Frecuencia get frecuencia => frecuenciaDesdeApi(credito.frecuencia);
  int get porVisita => valorPorVisita(credito.cuotaMensual, frecuencia);
  List<CuotaEstado> get cuotasEstado => cuotas
      .map((c) => CuotaEstado(id: c.id, numero: c.numero, vence: c.vence, valor: c.valor, pagado: c.pagado))
      .toList();
  Situacion situacionAl(DateTime hoy) => situacion(cuotasEstado, hoy);
  List<Abono> get abonosVigentes => abonos.where((a) => !a.anulado && a.estadoSync != EstadoSync.rechazado).toList();

  /// Pagó algo desde `desde` (inclusive, en hora de Ecuador)?
  bool pagoDesde(DateTime desde) {
    final inicioUtc = DateTime.utc(desde.year, desde.month, desde.day, 5);
    return abonosVigentes.any((a) => !a.fechaHora.toUtc().isBefore(inicioUtc));
  }
}

class Repositorio {
  Repositorio(this.db);
  final BaseLocal db;

  // ---------------- Lectura ----------------

  /// Se emite de nuevo cada vez que cambian créditos, cuotas o abonos.
  Stream<List<CreditoVista>> observarCartera() {
    final disparador = db.customSelect('SELECT 1', readsFrom: {db.creditos, db.cuotas, db.abonos, db.clientes}).watch();
    return disparador.asyncMap((_) => cartera());
  }

  Future<List<CreditoVista>> cartera() async {
    final creditos = await (db.select(db.creditos)..where((c) => c.estado.isIn(['VIGENTE', 'EN_MORA']))).get();
    final clientes = {for (final c in await db.select(db.clientes).get()) c.id: c};
    final sectores = {for (final s in await db.select(db.sectores).get()) s.id: s};
    final cuotas = await (db.select(db.cuotas)..orderBy([(c) => OrderingTerm.asc(c.numero)])).get();
    final abonos = await (db.select(db.abonos)..orderBy([(a) => OrderingTerm.asc(a.fechaHora)])).get();
    final res = <CreditoVista>[];
    for (final cr in creditos) {
      final cliente = clientes[cr.clienteId];
      if (cliente == null) continue;
      res.add(CreditoVista(
        credito: cr,
        cliente: cliente,
        sector: sectores[cliente.sectorId],
        cuotas: cuotas.where((c) => c.creditoId == cr.id).toList(),
        abonos: abonos.where((a) => a.creditoId == cr.id).toList(),
      ));
    }
    return res;
  }

  Stream<List<Abono>> observarPendientes() =>
      (db.select(db.abonos)..where((a) => a.estadoSync.equalsValue(EstadoSync.pendiente))).watch();

  Stream<int> observarCantidadPendientes() {
    final q = db.customSelect(
      'SELECT (SELECT COUNT(*) FROM abonos WHERE estado_sync = 0) + (SELECT COUNT(*) FROM visitas WHERE estado_sync = 0)'
      ' + (SELECT COUNT(*) FROM problemas WHERE estado_sync = 0) AS n',
      readsFrom: {db.abonos, db.visitas, db.problemas},
    );
    return q.watchSingle().map((r) => r.read<int>('n'));
  }

  /// Problemas reportados sobre un cliente, el más reciente primero.
  Stream<List<Problema>> observarProblemas(String clienteId) => (db.select(db.problemas)
        ..where((p) => p.clienteId.equals(clienteId))
        ..orderBy([(p) => OrderingTerm.desc(p.fechaHora)]))
      .watch();

  /// Abonos y visitas de este teléfono en un día (para el resumen).
  Future<({List<Abono> abonos, List<Visita> visitas})> delDia(DateTime dia) async {
    final inicio = DateTime.utc(dia.year, dia.month, dia.day, 5);
    final fin = inicio.add(const Duration(days: 1));
    final abonos = await (db.select(db.abonos)
          ..where((a) => a.local.equals(true) & a.fechaHora.isBetweenValues(inicio, fin))
          ..orderBy([(a) => OrderingTerm.asc(a.fechaHora)]))
        .get();
    final visitas = await (db.select(db.visitas)..where((v) => v.fechaHora.isBetweenValues(inicio, fin))).get();
    return (abonos: abonos, visitas: visitas);
  }

  // ---------------- Escritura local (sin señal) ----------------

  /// Registra un abono en el teléfono: lo aplica a las cuotas localmente y lo deja pendiente de subir.
  Future<Abono> registrarAbono({
    required String creditoId,
    required int monto,
    String formaPago = 'EFECTIVO',
    String? observacion,
    double? latitud,
    double? longitud,
    DateTime? ahora,
  }) {
    return db.transaction(() async {
      final cuotas = await (db.select(db.cuotas)..where((c) => c.creditoId.equals(creditoId))).get();
      final aplicaciones = aplicarAbono(
        cuotas.map((c) => CuotaEstado(id: c.id, numero: c.numero, vence: c.vence, valor: c.valor, pagado: c.pagado)).toList(),
        monto,
      );
      final prefijo = await db.ajuste('prefijoRecibo') ?? 'SIN';
      final correlativo = int.parse(await db.ajuste('ultimoRecibo') ?? '0') + 1;
      await db.guardarAjuste('ultimoRecibo', '$correlativo');

      final abono = AbonosCompanion.insert(
        id: _uuid.v4(),
        creditoId: creditoId,
        monto: monto,
        formaPago: Value(formaPago),
        fechaHora: (ahora ?? DateTime.now()).toUtc(),
        numeroRecibo: numeroRecibo(prefijo, correlativo),
        observacion: Value(observacion),
        latitud: Value(latitud),
        longitud: Value(longitud),
        local: const Value(true),
        estadoSync: EstadoSync.pendiente,
      );
      await db.into(db.abonos).insert(abono);
      for (final a in aplicaciones) {
        final c = cuotas.firstWhere((x) => x.id == a.cuotaId);
        await (db.update(db.cuotas)..where((x) => x.id.equals(c.id))).write(CuotasCompanion(pagado: Value(c.pagado + a.monto)));
      }
      final credito = await (db.select(db.creditos)..where((c) => c.id.equals(creditoId))).getSingle();
      await (db.update(db.creditos)..where((c) => c.id.equals(creditoId)))
          .write(CreditosCompanion(saldo: Value(credito.saldo - monto)));
      return (db.select(db.abonos)..where((x) => x.id.equals(abono.id.value))).getSingle();
    });
  }

  Future<void> registrarVisita({
    required String clienteId,
    String? creditoId,
    required String resultado,
    DateTime? fechaPromesa,
    String? observacion,
    double? latitud,
    double? longitud,
    String? abonoId,
  }) =>
      db.into(db.visitas).insert(VisitasCompanion.insert(
            id: _uuid.v4(),
            clienteId: clienteId,
            creditoId: Value(creditoId),
            fechaHora: DateTime.now().toUtc(),
            resultado: resultado,
            fechaPromesa: Value(fechaPromesa),
            observacion: Value(observacion),
            latitud: Value(latitud),
            longitud: Value(longitud),
            abonoId: Value(abonoId),
            estadoSync: EstadoSync.pendiente,
          ));

  Future<void> reportarProblema({
    required String clienteId,
    String? creditoId,
    required String tipo,
    required String descripcion,
    double? latitud,
    double? longitud,
  }) =>
      db.into(db.problemas).insert(ProblemasCompanion.insert(
            id: _uuid.v4(),
            clienteId: clienteId,
            creditoId: Value(creditoId),
            tipo: tipo,
            descripcion: descripcion,
            fechaHora: DateTime.now().toUtc(),
            latitud: Value(latitud),
            longitud: Value(longitud),
            estadoSync: EstadoSync.pendiente,
          ));

  // ---------------- Sincronización ----------------

  Future<Map<String, dynamic>> paqueteSubida() async {
    final abonos = await (db.select(db.abonos)
          ..where((a) => a.estadoSync.equalsValue(EstadoSync.pendiente))
          ..orderBy([(a) => OrderingTerm.asc(a.fechaHora)]))
        .get();
    final visitas = await (db.select(db.visitas)..where((v) => v.estadoSync.equalsValue(EstadoSync.pendiente))).get();
    final problemas = await (db.select(db.problemas)..where((p) => p.estadoSync.equalsValue(EstadoSync.pendiente))).get();
    return {
      'abonos': [
        for (final a in abonos)
          {
            'id': a.id,
            'creditoId': a.creditoId,
            'monto': aDecimal(a.monto),
            'formaPago': a.formaPago,
            'fechaHora': a.fechaHora.toUtc().toIso8601String(),
            'numeroRecibo': a.numeroRecibo,
            if (a.observacion != null) 'observacion': a.observacion,
            if (a.latitud != null) 'latitud': a.latitud,
            if (a.longitud != null) 'longitud': a.longitud,
          }
      ],
      'visitas': [
        for (final v in visitas)
          {
            'id': v.id,
            'clienteId': v.clienteId,
            if (v.creditoId != null) 'creditoId': v.creditoId,
            'fechaHora': v.fechaHora.toUtc().toIso8601String(),
            'resultado': v.resultado,
            if (v.fechaPromesa != null) 'fechaPromesa': v.fechaPromesa!.toIso8601String().substring(0, 10),
            if (v.observacion != null) 'observacion': v.observacion,
            if (v.latitud != null) 'latitud': v.latitud,
            if (v.longitud != null) 'longitud': v.longitud,
            // Solo se envía el abono si el servidor ya lo tiene o lo recibe en este mismo paquete.
            if (v.abonoId != null) 'abonoId': v.abonoId,
          }
      ],
      'problemas': [
        for (final p in problemas)
          {
            'id': p.id,
            'clienteId': p.clienteId,
            if (p.creditoId != null) 'creditoId': p.creditoId,
            'tipo': p.tipo,
            'descripcion': p.descripcion,
            'fechaHora': p.fechaHora.toUtc().toIso8601String(),
            if (p.latitud != null) 'latitud': p.latitud,
            if (p.longitud != null) 'longitud': p.longitud,
          }
      ],
    };
  }

  /// Marca lo subido según la respuesta del servidor y reemplaza los créditos tocados (gana el servidor).
  Future<({int aplicados, int rechazados})> aplicarRespuestaSubida(Map<String, dynamic> r) {
    return db.transaction(() async {
      var aplicados = 0;
      var rechazados = 0;
      Future<void> marcar(TableInfo tabla, List items) async {
        for (final item in items.cast<Map<String, dynamic>>()) {
          final ok = item['estado'] == 'APLICADO' || item['estado'] == 'DUPLICADO';
          ok ? aplicados++ : rechazados++;
          final estado = ok ? EstadoSync.sincronizado : EstadoSync.rechazado;
          if (tabla == db.abonos) {
            await (db.update(db.abonos)..where((a) => a.id.equals(item['id'] as String)))
                .write(AbonosCompanion(estadoSync: Value(estado), errorSync: Value(item['error'] as String?)));
          } else if (tabla == db.problemas) {
            await (db.update(db.problemas)..where((p) => p.id.equals(item['id'] as String)))
                .write(ProblemasCompanion(estadoSync: Value(estado), errorSync: Value(item['error'] as String?)));
          } else {
            await (db.update(db.visitas)..where((v) => v.id.equals(item['id'] as String)))
                .write(VisitasCompanion(estadoSync: Value(estado), errorSync: Value(item['error'] as String?)));
          }
        }
      }

      await marcar(db.abonos, r['abonos'] as List);
      await marcar(db.visitas, r['visitas'] as List);
      await marcar(db.problemas, r['problemas'] as List? ?? const []);
      for (final c in (r['creditos'] as List).cast<Map<String, dynamic>>()) {
        await _guardarCredito(c);
      }
      return (aplicados: aplicados, rechazados: rechazados);
    });
  }

  /// Guarda la bajada. Sin `desde` reemplaza la cartera completa, conservando lo pendiente de subir.
  Future<void> guardarBajada(Map<String, dynamic> b, {required bool completa}) {
    return db.transaction(() async {
      if (completa) {
        await db.delete(db.sectores).go();
        await db.delete(db.clientes).go();
        await db.delete(db.creditos).go();
        await db.delete(db.cuotas).go();
        await (db.delete(db.abonos)..where((a) => a.estadoSync.equalsValue(EstadoSync.sincronizado))).go();
        await (db.delete(db.problemas)..where((p) => p.estadoSync.equalsValue(EstadoSync.sincronizado))).go();
      }
      final cobrador = b['cobrador'] as Map<String, dynamic>?;
      if (cobrador != null) {
        await db.guardarAjuste('prefijoRecibo', cobrador['prefijoRecibo'] as String);
        // El correlativo local nunca retrocede: puede haber recibos aún sin subir.
        final local = int.parse(await db.ajuste('ultimoRecibo') ?? '0');
        final servidor = cobrador['ultimoRecibo'] as int;
        if (servidor > local) await db.guardarAjuste('ultimoRecibo', '$servidor');
      }
      final ruta = b['ruta'] as Map<String, dynamic>?;
      if (ruta != null) {
        await db.guardarAjuste('rutaNombre', ruta['nombre'] as String);
        await db.guardarAjuste('diasCobro', (ruta['diasCobro'] as List).join(','));
        await db.guardarAjuste('diasRepaso', (ruta['diasRepaso'] as List).join(','));
      }
      for (final s in (b['sectores'] as List).cast<Map<String, dynamic>>()) {
        await db.into(db.sectores).insertOnConflictUpdate(
            SectoresCompanion.insert(id: s['id'] as String, nombre: s['nombre'] as String, orden: Value(s['orden'] as int)));
      }
      for (final c in (b['clientes'] as List).cast<Map<String, dynamic>>()) {
        await db.into(db.clientes).insertOnConflictUpdate(ClientesCompanion.insert(
              id: c['id'] as String,
              cedula: c['cedula'] as String,
              nombres: c['nombres'] as String,
              apellidos: c['apellidos'] as String,
              telefono: Value(c['telefono'] as String?),
              direccion: c['direccion'] as String,
              referencia: Value(c['referencia'] as String?),
              sectorId: c['sectorId'] as String,
              latitud: Value(_numero(c['latitud'])),
              longitud: Value(_numero(c['longitud'])),
            ));
      }
      for (final c in (b['creditos'] as List).cast<Map<String, dynamic>>()) {
        await _guardarCredito(c);
      }
      for (final a in (b['abonos'] as List).cast<Map<String, dynamic>>()) {
        await db.into(db.abonos).insertOnConflictUpdate(AbonosCompanion.insert(
              id: a['id'] as String,
              creditoId: a['creditoId'] as String,
              monto: aCentavos(a['monto']),
              formaPago: Value(a['formaPago'] as String),
              fechaHora: DateTime.parse(a['fechaHora'] as String),
              numeroRecibo: a['numeroRecibo'] as String,
              observacion: Value(a['observacion'] as String?),
              anulado: Value(a['estado'] == 'ANULADO'),
              estadoSync: EstadoSync.sincronizado,
            ));
      }
      for (final p in (b['problemas'] as List? ?? const []).cast<Map<String, dynamic>>()) {
        await db.into(db.problemas).insertOnConflictUpdate(ProblemasCompanion.insert(
              id: p['id'] as String,
              clienteId: p['clienteId'] as String,
              creditoId: Value(p['creditoId'] as String?),
              tipo: p['tipo'] as String,
              descripcion: p['descripcion'] as String,
              fechaHora: DateTime.parse(p['fechaHora'] as String),
              latitud: Value(_numero(p['latitud'])),
              longitud: Value(_numero(p['longitud'])),
              estado: Value(p['estado'] as String),
              resolucion: Value(p['resolucion'] as String?),
              estadoSync: EstadoSync.sincronizado,
            ));
      }
      await db.guardarAjuste('ultimaBajada', b['servidorHora'] as String);
    });
  }

  Future<void> _guardarCredito(Map<String, dynamic> c) async {
    final id = c['id'] as String;
    final estado = c['estado'] as String;
    await (db.delete(db.cuotas)..where((q) => q.creditoId.equals(id))).go();
    if (estado == 'CANCELADO' || estado == 'ANULADO') {
      await (db.delete(db.creditos)..where((x) => x.id.equals(id))).go();
      return;
    }
    final detalles = (c['detalles'] as List?)?.cast<Map<String, dynamic>>();
    final articulos = detalles
        ?.map((d) {
          final a = d['articulo'] as Map<String, dynamic>;
          final nombre = [a['descripcion'], a['marca'], a['modelo']].whereType<String>().join(' ');
          return d['serie'] != null ? '$nombre (serie ${d['serie']})' : nombre;
        })
        .join(', ');
    final existente = await (db.select(db.creditos)..where((x) => x.id.equals(id))).getSingleOrNull();
    await db.into(db.creditos).insertOnConflictUpdate(CreditosCompanion.insert(
          id: id,
          numero: c['numero'] as int,
          clienteId: c['clienteId'] as String,
          frecuencia: c['frecuencia'] as String,
          plazo: c['plazo'] as int,
          cuotaMensual: aCentavos(c['valorCuotaMensual']),
          saldo: aCentavos(c['saldo']),
          estado: estado,
          fechaCredito: DateTime.parse(c['fechaCredito'] as String),
          articulos: articulos ?? existente?.articulos ?? '',
        ));
    for (final q in (c['cuotas'] as List).cast<Map<String, dynamic>>()) {
      await db.into(db.cuotas).insert(CuotasCompanion.insert(
            id: q['id'] as String,
            creditoId: id,
            numero: q['numero'] as int,
            vence: DateTime.parse(q['fechaVencimiento'] as String),
            valor: aCentavos(q['valor']),
            pagado: aCentavos(q['valorPagado']),
          ));
    }
  }

  static double? _numero(Object? v) => v == null ? null : double.tryParse(v.toString());
}
