/** Cliente HTTP de la API. El token se guarda en localStorage. */

const CLAVE_TOKEN = 'gd-cobro-token'

export class ErrorApi extends Error {
  estado: number
  constructor(estado: number, mensaje: string) {
    super(mensaje)
    this.estado = estado
  }
}

export const token = {
  obtener: () => localStorage.getItem(CLAVE_TOKEN),
  guardar: (t: string) => localStorage.setItem(CLAVE_TOKEN, t),
  borrar: () => localStorage.removeItem(CLAVE_TOKEN),
}

export async function api<T = unknown>(ruta: string, opciones: { metodo?: string; cuerpo?: unknown } = {}): Promise<T> {
  const t = token.obtener()
  const res = await fetch(`/api${ruta}`, {
    method: opciones.metodo ?? (opciones.cuerpo ? 'POST' : 'GET'),
    headers: {
      ...(opciones.cuerpo ? { 'Content-Type': 'application/json' } : {}),
      ...(t ? { Authorization: `Bearer ${t}` } : {}),
    },
    body: opciones.cuerpo ? JSON.stringify(opciones.cuerpo) : undefined,
  })
  if (res.status === 401 && t) {
    token.borrar()
    window.location.assign('/login')
  }
  const datos = res.headers.get('content-type')?.includes('json') ? await res.json() : null
  if (!res.ok) {
    const mensaje = Array.isArray(datos?.message) ? datos.message.join('. ') : (datos?.message ?? res.statusText)
    throw new ErrorApi(res.status, mensaje)
  }
  return datos as T
}

export const consulta = (ruta: string) => () => api(ruta)

// ---------- Tipos de la API ----------
export type Rol = 'ADMINISTRADOR' | 'SECRETARIA' | 'COBRADOR'
export type Frecuencia = 'SEMANAL' | 'QUINCENAL' | 'MENSUAL'

export interface Sector { id: string; nombre: string; rutaId: string; orden: number }
export interface Ruta {
  id: string
  nombre: string
  grupoCobro: string
  diasCobro: number[]
  diasRepaso: number[]
  sectores: Sector[]
  cobradores: { id: string; prefijoRecibo: string; usuario: { nombre: string } }[]
}
export interface Cliente {
  id: string
  cedula: string
  nombres: string
  apellidos: string
  telefono: string | null
  direccion: string
  referencia: string | null
  sectorId: string
  estado: 'ACTIVO' | 'INACTIVO'
  sector?: Sector & { ruta: { id: string; nombre: string } }
}
export interface Articulo { id: string; descripcion: string; marca: string | null; modelo: string | null; precioCredito: string | null }
export interface Cuota { id: string; numero: number; fechaVencimiento: string; valor: string; valorPagado: string; estado: string }
export interface Abono {
  id: string
  fechaHora: string
  monto: string
  formaPago: 'EFECTIVO' | 'TRANSFERENCIA'
  numeroRecibo: string
  estado: 'REGISTRADO' | 'ANULADO'
  observacion: string | null
  motivoAnulacion: string | null
  cobradorId: string | null
}
export interface Credito {
  id: string
  numero: number
  fechaCredito: string
  montoTotal: string
  entrada: string
  frecuencia: Frecuencia
  plazo: number
  valorCuotaMensual: string
  saldo: string
  estado: 'VIGENTE' | 'EN_MORA' | 'CANCELADO' | 'ANULADO'
  cliente: Pick<Cliente, 'id' | 'cedula' | 'nombres' | 'apellidos'>
}
export interface Cartilla extends Credito {
  observacion: string | null
  cliente: Cliente & { sector: Sector & { ruta: { nombre: string } } }
  cobrador: { usuario: { nombre: string } } | null
  detalles: { id: string; serie: string | null; precio: string; articulo: Articulo }[]
  cuotas: Cuota[]
  abonos: Abono[]
  visitas: { id: string; fechaHora: string; resultado: string; observacion: string | null; fechaPromesa: string | null }[]
  resumen: { valorPorVisita: string; atrasado: string; faltaMesActual: string; cuotasPagadas: number }
}
export interface Pagina<T> { total: number; datos: T[] }
export interface Usuario {
  id: string
  nombre: string
  usuario: string
  rol: Rol
  estado: 'ACTIVO' | 'INACTIVO'
  cobrador: { id: string; cedula: string; telefono: string | null; prefijoRecibo: string; rutaId: string | null; ruta: { nombre: string } | null } | null
}
