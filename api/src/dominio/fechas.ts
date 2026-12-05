/** Utilidades de fecha. Las fechas sin hora se manejan como medianoche UTC. */

export const ZONA_ECUADOR = 'America/Guayaquil';

export function soloFecha(fecha: Date): Date {
  return new Date(
    Date.UTC(fecha.getUTCFullYear(), fecha.getUTCMonth(), fecha.getUTCDate()),
  );
}

/** Fecha de hoy en Ecuador (UTC-5), como fecha sin hora. */
export function hoyEnEcuador(ahora: Date = new Date()): Date {
  const enEcuador = new Date(ahora.getTime() - 5 * 60 * 60 * 1000);
  return soloFecha(enEcuador);
}

/** Último día del mes que está `meses` después del mes de `fecha`. */
export function finDeMes(fecha: Date, meses: number): Date {
  return new Date(
    Date.UTC(fecha.getUTCFullYear(), fecha.getUTCMonth() + meses + 1, 0),
  );
}

/** Día ISO de la semana: 1 = lunes ... 7 = domingo. */
export function diaIso(fecha: Date): number {
  const dia = fecha.getUTCDay();
  return dia === 0 ? 7 : dia;
}

/** Rango UTC [gte, lt) de un día en hora de Ecuador (UTC-5, sin horario de verano). */
export function rangoDiaEcuador(fecha: string) {
  const inicio = new Date(`${fecha.slice(0, 10)}T05:00:00Z`);
  return { gte: inicio, lt: new Date(inicio.getTime() + 24 * 60 * 60 * 1000) };
}
