/// Prueba contra una API real con los datos del seed:
///   flutter test test/integracion_api_test.dart --dart-define=API_URL=http://localhost:3000
@TestOn('vm')
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gd_cobro/datos/api.dart';
import 'package:gd_cobro/datos/base_local.dart';
import 'package:gd_cobro/datos/repositorio.dart';
import 'package:gd_cobro/datos/sincronizacion.dart';

const servidor = String.fromEnvironment('API_URL');

void main() {
  test('el cobrador reporta un problema y recibe la resolución del supervisor', () async {
    final login = await ApiCobro(servidor: servidor).login('cobrador1', 'cobra123');
    final db = BaseLocal(NativeDatabase.memory());
    final repo = Repositorio(db);
    final sync = Sincronizador(repo, ApiCobro(servidor: servidor, token: login['accessToken'] as String));
    expect((await sync.sincronizar()).ok, isTrue);
    final v = (await repo.cartera()).first;

    await repo.reportarProblema(clienteId: v.cliente.id, creditoId: v.credito.id, tipo: 'RECLAMO_SALDO', descripcion: 'Dice que ya pagó la cuota 3');
    var r = await sync.sincronizar();
    expect((r.ok, r.subidos), (true, 1), reason: r.error);
    final id = (await repo.observarProblemas(v.cliente.id).first).first.id;

    final admin = await ApiCobro(servidor: servidor).login('admin', 'admin123');
    final supervisor = ApiCobro(servidor: servidor, token: admin['accessToken'] as String);
    expect((await supervisor.problemas(estado: 'ABIERTO')).any((p) => p['id'] == id), isTrue);
    await supervisor.cambiarEstadoProblema(id, 'RESUELTO', resolucion: 'Se revisó el recibo: el saldo está correcto');

    r = await sync.sincronizar();
    expect(r.ok, isTrue, reason: r.error);
    final p = (await repo.observarProblemas(v.cliente.id).first).firstWhere((x) => x.id == id);
    expect((p.estado, p.resolucion), ('RESUELTO', 'Se revisó el recibo: el saldo está correcto'));
    await db.close();
  });

  test('login, bajada de la ruta, abono sin señal y subida idempotente', () async {
    final login = await ApiCobro(servidor: servidor).login('cobrador1', 'cobra123');
    final api = ApiCobro(servidor: servidor, token: login['accessToken'] as String);
    final db = BaseLocal(NativeDatabase.memory());
    final repo = Repositorio(db);
    final sync = Sincronizador(repo, api);

    var r = await sync.sincronizar();
    expect(r.ok, isTrue, reason: r.error);
    final cartera = await repo.cartera();
    expect(cartera, isNotEmpty);

    final v = cartera.first;
    final antes = v.credito.saldo;
    final abono = await repo.registrarAbono(creditoId: v.credito.id, monto: 100);
    await repo.registrarVisita(clienteId: v.cliente.id, creditoId: v.credito.id, resultado: 'PAGO', abonoId: abono.id);

    r = await sync.sincronizar();
    expect(r.ok, isTrue, reason: r.error);
    expect(r.subidos, 2);
    final despues = (await repo.cartera()).firstWhere((c) => c.credito.id == v.credito.id);
    expect(despues.credito.saldo, antes - 100);

    // Reenviar el mismo abono (como si se perdiera la respuesta) no lo duplica.
    final repetido = await api.subida({
      'abonos': [
        {
          'id': abono.id,
          'creditoId': abono.creditoId,
          'monto': '1.00',
          'fechaHora': abono.fechaHora.toIso8601String(),
          'numeroRecibo': abono.numeroRecibo,
        }
      ],
      'visitas': [],
    });
    expect((repetido['abonos'] as List).first['estado'], 'DUPLICADO');
    expect(((repetido['creditos'] as List).first as Map)['saldo'], isNot(equals(antes)));
    await db.close();
  }, skip: servidor.isEmpty ? 'Defina API_URL para probar contra la API' : false);
}
