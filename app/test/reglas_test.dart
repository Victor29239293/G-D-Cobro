import 'package:flutter_test/flutter_test.dart';
import 'package:gd_cobro/dominio/reglas.dart';

DateTime d(String s) => DateTime.parse('${s}T00:00:00Z');

void main() {
  test('dinero en centavos sin errores de flotante', () {
    expect(aCentavos('480.00'), 48000);
    expect(aCentavos('0.1'), 10);
    expect(aCentavos(40), 4000);
    expect(aDecimal(1005), '10.05');
    expect(dinero(4000), r'$40,00');
  });

  test(r'$40 al mes: $10 semanal, $20 quincenal, $40 mensual', () {
    expect(valorPorVisita(4000, Frecuencia.semanal), 1000);
    expect(valorPorVisita(4000, Frecuencia.quincenal), 2000);
    expect(valorPorVisita(4000, Frecuencia.mensual), 4000);
  });

  final cuotas = [
    CuotaEstado(id: 'c2', numero: 2, vence: d('2026-03-31'), valor: 4000, pagado: 0),
    CuotaEstado(id: 'c1', numero: 1, vence: d('2026-02-28'), valor: 4000, pagado: 3000),
    CuotaEstado(id: 'c3', numero: 3, vence: d('2026-04-30'), valor: 4000, pagado: 0),
  ];

  test('el abono va primero a la cuota más antigua', () {
    final r = aplicarAbono(cuotas, 2000);
    expect(r.map((a) => (a.cuotaId, a.monto)), [('c1', 1000), ('c2', 1000)]);
    expect(() => aplicarAbono(cuotas, 9001), throwsArgumentError);
    expect(() => aplicarAbono(cuotas, 0), throwsArgumentError);
  });

  test('atrasado al cerrar el mes sin completar la cuota', () {
    expect(situacion(cuotas, d('2026-02-28')).atrasado, 0);
    final s = situacion(cuotas, d('2026-03-10'));
    expect(s.atrasado, 1000);
    expect(s.faltaMesActual, 4000);
  });

  test('día de cobro, repaso y último día de cobro', () {
    // 2026-12-07 es lunes
    expect(tipoDia(d('2026-12-07'), [1, 2], [3]), TipoDia.cobro);
    expect(tipoDia(d('2026-12-09'), [1, 2], [3]), TipoDia.repaso);
    expect(tipoDia(d('2026-12-10'), [1, 2], [3]), TipoDia.libre);
    expect(ultimoDiaCobro(d('2026-12-09'), [1, 2]), d('2026-12-08'));
  });

  test('número de recibo y teléfono para WhatsApp', () {
    expect(numeroRecibo('R1', 125), 'R1-125');
    expect(telefonoWhatsapp('099 123 4567'), '593991234567');
    expect(telefonoWhatsapp('042345678'), isNull);
  });
}
