import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gd_cobro/datos/base_local.dart';
import 'package:gd_cobro/datos/repositorio.dart';
import 'package:gd_cobro/dominio/lista_del_dia.dart';
import 'package:gd_cobro/dominio/reglas.dart';

Map<String, dynamic> credito(String id, String clienteId, {String saldo = '480', List<int> pagadas = const []}) => {
      'id': id,
      'numero': id.hashCode.abs() % 1000,
      'clienteId': clienteId,
      'fechaCredito': '2026-10-10T00:00:00.000Z',
      'frecuencia': 'SEMANAL',
      'plazo': 12,
      'valorCuotaMensual': '40',
      'saldo': saldo,
      'estado': 'VIGENTE',
      'detalles': [
        {
          'serie': 'S1',
          'articulo': {'descripcion': 'Lavadora', 'marca': 'LG', 'modelo': 'WT'}
        }
      ],
      'cuotas': [
        for (var n = 1; n <= 12; n++)
          {
            'id': '$id-c$n',
            'numero': n,
            'fechaVencimiento': DateTime.utc(2026, 11 + n, 0).toIso8601String(),
            'valor': '40',
            'valorPagado': pagadas.contains(n) ? '40' : '0',
          }
      ],
    };

Map<String, dynamic> cliente(String id, String apellido, String sectorId) => {
      'id': id,
      'cedula': '09${id.hashCode.abs()}'.padRight(10, '0').substring(0, 10),
      'nombres': 'Cliente',
      'apellidos': apellido,
      'telefono': '0991234567',
      'direccion': 'Calle 1',
      'referencia': null,
      'sectorId': sectorId,
      'latitud': null,
      'longitud': null,
    };

Map<String, dynamic> bajada() => {
      'servidorHora': '2026-12-07T13:00:00.000Z',
      'cobrador': {'id': 'cob1', 'prefijoRecibo': 'R1', 'ultimoRecibo': 41},
      'ruta': {'nombre': 'Ruta 1', 'diasCobro': [1, 2], 'diasRepaso': [3]},
      'sectores': [
        {'id': 's1', 'nombre': 'Sector A', 'orden': 0},
        {'id': 's2', 'nombre': 'Sector B', 'orden': 1},
      ],
      'clientes': [cliente('a', 'Andrade', 's2'), cliente('b', 'Bravo', 's1')],
      'creditos': [credito('ca', 'a'), credito('cb', 'b', saldo: '440', pagadas: [1])],
      'abonos': <Map<String, dynamic>>[],
    };

void main() {
  late BaseLocal db;
  late Repositorio repo;

  setUp(() async {
    db = BaseLocal(NativeDatabase.memory());
    repo = Repositorio(db);
    await repo.guardarBajada(bajada(), completa: true);
  });
  tearDown(() => db.close());

  test('la bajada guarda la cartera, el prefijo y los días de la ruta', () async {
    final cartera = await repo.cartera();
    expect(cartera, hasLength(2));
    expect(await db.ajuste('prefijoRecibo'), 'R1');
    expect(await db.ajuste('diasRepaso'), '3');
    expect(cartera.firstWhere((c) => c.credito.id == 'ca').credito.articulos, 'Lavadora LG WT (serie S1)');
  });

  test('un abono sin señal se aplica localmente, numera el recibo y queda pendiente', () async {
    final abono = await repo.registrarAbono(creditoId: 'ca', monto: 1000);
    expect(abono.numeroRecibo, 'R1-42');
    expect(abono.estadoSync, EstadoSync.pendiente);
    final v = (await repo.cartera()).firstWhere((c) => c.credito.id == 'ca');
    expect(v.credito.saldo, 47000);
    expect(v.cuotas.first.pagado, 1000);

    final segundo = await repo.registrarAbono(creditoId: 'ca', monto: 1000);
    expect(segundo.numeroRecibo, 'R1-43');

    final paquete = await repo.paqueteSubida();
    expect((paquete['abonos'] as List).map((a) => a['monto']), ['10.00', '10.00']);
    expect(() => repo.registrarAbono(creditoId: 'ca', monto: 999999), throwsArgumentError);
  });

  test('la respuesta del servidor marca lo subido y su versión del crédito gana', () async {
    final a1 = await repo.registrarAbono(creditoId: 'ca', monto: 1000);
    final a2 = await repo.registrarAbono(creditoId: 'ca', monto: 2000);
    final servidor = credito('ca', 'a', saldo: '470')
      ..['cuotas'] = [
        for (var n = 1; n <= 12; n++)
          {
            'id': 'ca-c$n',
            'numero': n,
            'fechaVencimiento': DateTime.utc(2026, 11 + n, 0).toIso8601String(),
            'valor': '40',
            'valorPagado': n == 1 ? '10' : '0',
          }
      ];
    final r = await repo.aplicarRespuestaSubida({
      'abonos': [
        {'id': a1.id, 'estado': 'APLICADO'},
        {'id': a2.id, 'estado': 'RECHAZADO', 'error': 'Crédito anulado'},
      ],
      'visitas': [],
      'creditos': [servidor],
    });
    expect((r.aplicados, r.rechazados), (1, 1));
    final v = (await repo.cartera()).firstWhere((c) => c.credito.id == 'ca');
    expect(v.credito.saldo, 47000);
    expect(v.abonos.firstWhere((a) => a.id == a2.id).errorSync, 'Crédito anulado');
    expect((await repo.paqueteSubida())['abonos'], isEmpty);
  });

  test('la bajada completa conserva lo pendiente de subir', () async {
    await repo.registrarAbono(creditoId: 'cb', monto: 1000);
    await repo.guardarBajada(bajada(), completa: true);
    expect((await repo.paqueteSubida())['abonos'], hasLength(1));
    // el correlativo local no retrocede aunque el servidor diga 41
    expect(await db.ajuste('ultimoRecibo'), '42');
  });

  test('lista del día: ordena por sector y en repaso oculta a quienes ya pagaron', () async {
    final lunes = DateTime.utc(2026, 12, 7);
    var lista = listaDelDia(cartera: await repo.cartera(), hoy: lunes, diasCobro: [1, 2], diasRepaso: [3]);
    expect(lista.map((i) => i.vista.cliente.apellidos), ['Bravo', 'Andrade']); // Sector A antes que Sector B

    await repo.registrarAbono(creditoId: 'cb', monto: 1000, ahora: DateTime.utc(2026, 12, 8, 15)); // martes, día de cobro
    final miercoles = DateTime.utc(2026, 12, 9);
    lista = listaDelDia(cartera: await repo.cartera(), hoy: miercoles, diasCobro: [1, 2], diasRepaso: [3]);
    expect(lista.map((i) => i.vista.cliente.apellidos), ['Andrade']);

    // al buscar se ve a todos, aunque sea día de repaso
    lista = listaDelDia(cartera: await repo.cartera(), hoy: miercoles, diasCobro: [1, 2], diasRepaso: [3], busqueda: 'bravo');
    expect(lista, hasLength(1));
  });

  test('un crédito cancelado en el servidor desaparece de la ruta', () async {
    final b = bajada();
    b['clientes'] = [];
    b['creditos'] = [credito('ca', 'a')..['estado'] = 'CANCELADO'];
    await repo.guardarBajada(b, completa: false);
    expect((await repo.cartera()).map((c) => c.credito.id), ['cb']);
    expect(valorPorVisita(4000, Frecuencia.semanal), 1000);
  });
}
