import { Centavos } from './dinero.js';
import { finDeMes, soloFecha } from './fechas.js';

export type Frecuencia = 'SEMANAL' | 'QUINCENAL' | 'MENSUAL';
export type EstadoCuota = 'PENDIENTE' | 'PARCIAL' | 'PAGADA' | 'VENCIDA';

export interface CuotaGenerada {
  numero: number;
  fechaVencimiento: Date;
  valor: Centavos;
}

export interface CuotaEstado {
  id: string;
  numero: number;
  fechaVencimiento: Date;
  valor: Centavos;
  valorPagado: Centavos;
}

export interface Aplicacion {
  cuotaId: string;
  monto: Centavos;
}

/**
 * Genera una cuota por mes, del 1 al plazo.
 * Vencimiento: fin de cada mes contado desde el mes siguiente a la fecha del crédito
 * (pendiente de confirmar con el almacén; ver "Preguntas abiertas" del diseño).
 */
export function generarCuotas(
  fechaCredito: Date,
  plazo: number,
  cuotaMensual: Centavos,
): CuotaGenerada[] {
  if (!Number.isInteger(plazo) || plazo < 1)
    throw new Error('El plazo debe ser un entero mayor a 0');
  if (!Number.isInteger(cuotaMensual) || cuotaMensual <= 0)
    throw new Error('La cuota mensual debe ser mayor a 0');
  const base = soloFecha(fechaCredito);
  return Array.from({ length: plazo }, (_, i) => ({
    numero: i + 1,
    fechaVencimiento: finDeMes(base, i + 1),
    valor: cuotaMensual,
  }));
}

/** Valor sugerido por visita: cuota ÷ 4 semanal, ÷ 2 quincenal, completa mensual. */
export function valorPorVisita(
  cuotaMensual: Centavos,
  frecuencia: Frecuencia,
): Centavos {
  const divisor =
    frecuencia === 'SEMANAL' ? 4 : frecuencia === 'QUINCENAL' ? 2 : 1;
  return Math.ceil(cuotaMensual / divisor);
}

/**
 * Reparte un abono entre las cuotas pendientes, la más antigua primero.
 * Lanza error si el abono supera el saldo pendiente.
 */
export function aplicarAbono(
  cuotas: CuotaEstado[],
  monto: Centavos,
): Aplicacion[] {
  if (!Number.isInteger(monto) || monto <= 0)
    throw new Error('El monto del abono debe ser mayor a 0');
  const pendiente = cuotas.reduce((s, c) => s + (c.valor - c.valorPagado), 0);
  if (monto > pendiente)
    throw new Error('El abono supera el saldo pendiente del crédito');

  const aplicaciones: Aplicacion[] = [];
  let restante = monto;
  for (const cuota of [...cuotas].sort((a, b) => a.numero - b.numero)) {
    if (restante === 0) break;
    const falta = cuota.valor - cuota.valorPagado;
    if (falta <= 0) continue;
    const aplicado = Math.min(falta, restante);
    aplicaciones.push({ cuotaId: cuota.id, monto: aplicado });
    restante -= aplicado;
  }
  return aplicaciones;
}

export function estadoCuota(
  cuota: Omit<CuotaEstado, 'id' | 'numero'>,
  hoy: Date,
): EstadoCuota {
  if (cuota.valorPagado >= cuota.valor) return 'PAGADA';
  if (soloFecha(cuota.fechaVencimiento) < soloFecha(hoy)) return 'VENCIDA';
  return cuota.valorPagado > 0 ? 'PARCIAL' : 'PENDIENTE';
}

/** Atrasado: terminó un mes sin completar la cuota mensual. Sin interés ni recargo. */
export function estaAtrasado(
  cuotas: Omit<CuotaEstado, 'id' | 'numero'>[],
  hoy: Date,
): boolean {
  return cuotas.some((c) => estadoCuota(c, hoy) === 'VENCIDA');
}

/**
 * Lo que falta para completar la cuota del mes en curso, más lo atrasado.
 * Es lo que la app resalta en la lista del día.
 */
export function faltaParaEstarAlDia(
  cuotas: Omit<CuotaEstado, 'id' | 'numero'>[],
  hoy: Date,
): {
  atrasado: Centavos;
  faltaMesActual: Centavos;
} {
  const dia = soloFecha(hoy);
  let atrasado = 0;
  let faltaMesActual = 0;
  const ordenadas = [...cuotas].sort(
    (a, b) => a.fechaVencimiento.getTime() - b.fechaVencimiento.getTime(),
  );
  const actual = ordenadas.find((c) => soloFecha(c.fechaVencimiento) >= dia);
  for (const c of ordenadas) {
    const falta = Math.max(0, c.valor - c.valorPagado);
    if (soloFecha(c.fechaVencimiento) < dia) atrasado += falta;
    else if (c === actual) faltaMesActual = falta;
  }
  return { atrasado, faltaMesActual };
}
