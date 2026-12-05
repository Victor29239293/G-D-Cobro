import {
  aplicarAbono,
  estaAtrasado,
  estadoCuota,
  faltaParaEstarAlDia,
  generarCuotas,
  valorPorVisita,
} from './credito.js';
import { aCentavos, aDecimal } from './dinero.js';

const d = (s: string) => new Date(`${s}T00:00:00Z`);

describe('dinero', () => {
  it('convierte entre decimal y centavos sin errores de flotante', () => {
    expect(aCentavos('480.00')).toBe(48000);
    expect(aCentavos('0.1')).toBe(10);
    expect(aCentavos(40)).toBe(4000);
    expect(aDecimal(1005)).toBe('10.05');
    expect(() => aCentavos('1.234')).toThrow();
  });
});

describe('generarCuotas', () => {
  it('crédito 12 × $40 genera 12 cuotas de $40 que suman $480', () => {
    const cuotas = generarCuotas(d('2026-01-15'), 12, 4000);
    expect(cuotas).toHaveLength(12);
    expect(cuotas.reduce((s, c) => s + c.valor, 0)).toBe(48000);
    expect(cuotas[0].fechaVencimiento).toEqual(d('2026-02-28'));
    expect(cuotas[11].fechaVencimiento).toEqual(d('2027-01-31'));
  });

  it('rechaza plazo o cuota inválidos', () => {
    expect(() => generarCuotas(d('2026-01-15'), 0, 4000)).toThrow();
    expect(() => generarCuotas(d('2026-01-15'), 12, 0)).toThrow();
  });
});

describe('valorPorVisita', () => {
  it('$40 al mes son $10 semanal, $20 quincenal, $40 mensual', () => {
    expect(valorPorVisita(4000, 'SEMANAL')).toBe(1000);
    expect(valorPorVisita(4000, 'QUINCENAL')).toBe(2000);
    expect(valorPorVisita(4000, 'MENSUAL')).toBe(4000);
  });
});

describe('aplicarAbono', () => {
  const cuotas = [
    {
      id: 'c2',
      numero: 2,
      fechaVencimiento: d('2026-03-31'),
      valor: 4000,
      valorPagado: 0,
    },
    {
      id: 'c1',
      numero: 1,
      fechaVencimiento: d('2026-02-28'),
      valor: 4000,
      valorPagado: 3000,
    },
    {
      id: 'c3',
      numero: 3,
      fechaVencimiento: d('2026-04-30'),
      valor: 4000,
      valorPagado: 0,
    },
  ];

  it('aplica primero a la cuota más antigua', () => {
    expect(aplicarAbono(cuotas, 2000)).toEqual([
      { cuotaId: 'c1', monto: 1000 },
      { cuotaId: 'c2', monto: 1000 },
    ]);
  });

  it('un abono semanal de $10 queda como parcial en la cuota correcta', () => {
    expect(aplicarAbono(cuotas, 1000)).toEqual([
      { cuotaId: 'c1', monto: 1000 },
    ]);
  });

  it('rechaza abonos mayores al saldo o no positivos', () => {
    expect(() => aplicarAbono(cuotas, 9001)).toThrow();
    expect(() => aplicarAbono(cuotas, 0)).toThrow();
  });
});

describe('atrasos', () => {
  const cuotas = [
    { fechaVencimiento: d('2026-02-28'), valor: 4000, valorPagado: 4000 },
    { fechaVencimiento: d('2026-03-31'), valor: 4000, valorPagado: 3000 },
    { fechaVencimiento: d('2026-04-30'), valor: 4000, valorPagado: 1000 },
  ];

  it('no está atrasado si el mes aún no termina', () => {
    expect(estaAtrasado(cuotas, d('2026-03-31'))).toBe(false);
    expect(estadoCuota(cuotas[1], d('2026-03-31'))).toBe('PARCIAL');
  });

  it('queda atrasado al terminar el mes sin completar los $40', () => {
    expect(estaAtrasado(cuotas, d('2026-04-01'))).toBe(true);
    expect(estadoCuota(cuotas[1], d('2026-04-01'))).toBe('VENCIDA');
    expect(estadoCuota(cuotas[0], d('2026-04-01'))).toBe('PAGADA');
  });

  it('calcula lo atrasado y lo que falta del mes actual', () => {
    expect(faltaParaEstarAlDia(cuotas, d('2026-04-10'))).toEqual({
      atrasado: 1000,
      faltaMesActual: 3000,
    });
  });
});
