const zona = 'America/Guayaquil'

export const dinero = (v: string | number | null | undefined) =>
  new Intl.NumberFormat('es-EC', { style: 'currency', currency: 'USD' }).format(Number(v ?? 0))

/** Fecha sin hora (las de la API vienen como medianoche UTC). */
export const fecha = (v: string | null | undefined) =>
  v ? new Intl.DateTimeFormat('es-EC', { timeZone: 'UTC', dateStyle: 'medium' }).format(new Date(v)) : ''

export const fechaHora = (v: string | null | undefined) =>
  v ? new Intl.DateTimeFormat('es-EC', { timeZone: zona, dateStyle: 'short', timeStyle: 'short' }).format(new Date(v)) : ''

/** Hoy en Ecuador, AAAA-MM-DD */
export const hoy = () => new Intl.DateTimeFormat('en-CA', { timeZone: zona }).format(new Date())

export const DIAS = ['', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom']

export const nombreCompleto = (c: { nombres: string; apellidos: string }) => `${c.apellidos} ${c.nombres}`

export const ETIQUETA_ESTADO: Record<string, { texto: string; color: 'default' | 'success' | 'warning' | 'error' | 'info' }> = {
  VIGENTE: { texto: 'Vigente', color: 'default' },
  EN_MORA: { texto: 'Atrasado', color: 'error' },
  CANCELADO: { texto: 'Cancelado', color: 'success' },
  ANULADO: { texto: 'Anulado', color: 'default' },
  PENDIENTE: { texto: 'Pendiente', color: 'default' },
  PARCIAL: { texto: 'Parcial', color: 'warning' },
  PAGADA: { texto: 'Pagada', color: 'success' },
  VENCIDA: { texto: 'Vencida', color: 'error' },
  REGISTRADO: { texto: 'Registrado', color: 'default' },
}

export const FRECUENCIAS = [
  { valor: 'SEMANAL', texto: 'Semanal' },
  { valor: 'QUINCENAL', texto: 'Quincenal' },
  { valor: 'MENSUAL', texto: 'Mensual' },
] as const
