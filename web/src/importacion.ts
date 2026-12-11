/** Plantilla de carga inicial: columnas, lectura del Excel y conversión a filas de la API. */
import type { CellValue, Row } from 'read-excel-file/browser'

export const COLUMNAS = [
  { clave: 'cedula', titulo: 'Cédula', ejemplo: '0912345678' },
  { clave: 'nombres', titulo: 'Nombres', ejemplo: 'María José' },
  { clave: 'apellidos', titulo: 'Apellidos', ejemplo: 'Pérez Vera' },
  { clave: 'telefono', titulo: 'Teléfono', ejemplo: '0991234567' },
  { clave: 'direccion', titulo: 'Dirección', ejemplo: 'Cdla. Las Palmas Mz 3' },
  { clave: 'referencia', titulo: 'Referencia', ejemplo: 'Frente a la tienda Don Lucho' },
  { clave: 'ruta', titulo: 'Ruta', ejemplo: 'Ruta 1' },
  { clave: 'sector', titulo: 'Sector', ejemplo: 'Sector A' },
  { clave: 'numeroCredito', titulo: 'N.º cartilla', ejemplo: 1520 },
  { clave: 'fechaCredito', titulo: 'Fecha crédito (AAAA-MM-DD)', ejemplo: '2026-06-15' },
  { clave: 'articulo', titulo: 'Artículo', ejemplo: 'Refrigeradora' },
  { clave: 'marca', titulo: 'Marca', ejemplo: 'Indurama' },
  { clave: 'modelo', titulo: 'Modelo', ejemplo: 'RI-480' },
  { clave: 'serie', titulo: 'Serie', ejemplo: 'IND2026X01' },
  { clave: 'plazo', titulo: 'Plazo (meses)', ejemplo: 12 },
  { clave: 'cuotaMensual', titulo: 'Cuota mensual', ejemplo: 40 },
  { clave: 'entrada', titulo: 'Entrada', ejemplo: 0 },
  { clave: 'frecuencia', titulo: 'Frecuencia (semanal/quincenal/mensual)', ejemplo: 'semanal' },
  { clave: 'saldoActual', titulo: 'Saldo actual', ejemplo: 280 },
] as const

export type FilaImportacion = Record<(typeof COLUMNAS)[number]['clave'], string | number | undefined>

const texto = (v: CellValue | null) => (v === null || v === undefined || v === '' ? undefined : String(v).trim())

function fechaIso(v: CellValue | null): string | undefined {
  if (v instanceof Date) return v.toISOString().slice(0, 10)
  const t = texto(v)
  if (!t) return undefined
  const dmy = /^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$/.exec(t) // 15/06/2026
  if (dmy) return `${dmy[3]}-${dmy[2].padStart(2, '0')}-${dmy[1].padStart(2, '0')}`
  return t.slice(0, 10)
}

const decimal = (v: CellValue | null) => {
  const t = texto(v)?.replace(',', '.').replace('$', '')
  return t === undefined ? undefined : Number(t).toFixed(2)
}

/** Convierte las filas del Excel (sin encabezado) a lo que espera POST /importacion/creditos. */
export function convertirFilas(filas: Row[]) {
  return filas
    .filter((f) => f.some((c) => texto(c) !== undefined))
    .map((f) => {
      const v = (clave: keyof FilaImportacion) => f[COLUMNAS.findIndex((c) => c.clave === clave)] ?? null
      const numero = texto(v('numeroCredito'))
      return {
        cedula: texto(v('cedula'))?.padStart(10, '0') ?? '',
        nombres: texto(v('nombres')) ?? '',
        apellidos: texto(v('apellidos')) ?? '',
        telefono: texto(v('telefono')),
        direccion: texto(v('direccion')) ?? '',
        referencia: texto(v('referencia')),
        ruta: texto(v('ruta')) ?? '',
        sector: texto(v('sector')) ?? '',
        numeroCredito: numero ? Number(numero) : undefined,
        fechaCredito: fechaIso(v('fechaCredito')) ?? '',
        articulo: texto(v('articulo')) ?? '',
        marca: texto(v('marca')),
        modelo: texto(v('modelo')),
        serie: texto(v('serie')),
        plazo: Number(texto(v('plazo')) ?? 0),
        cuotaMensual: decimal(v('cuotaMensual')) ?? '',
        entrada: decimal(v('entrada')),
        frecuencia: (texto(v('frecuencia')) ?? 'semanal').toUpperCase(),
        saldoActual: decimal(v('saldoActual')) ?? '',
      }
    })
}

/** Plantilla del historial de pagos: una fila por cada pago anotado en la cartilla. */
export const COLUMNAS_HISTORIAL = [
  { clave: 'numeroCredito', titulo: 'N.º cartilla', ejemplo: 1520 },
  { clave: 'cedula', titulo: 'Cédula (opcional, para comprobar)', ejemplo: '0912345678' },
  { clave: 'fecha', titulo: 'Fecha del pago (AAAA-MM-DD)', ejemplo: '2026-07-01' },
  { clave: 'monto', titulo: 'Monto', ejemplo: 40 },
  { clave: 'recibo', titulo: 'N.º recibo', ejemplo: '0153' },
  { clave: 'formaPago', titulo: 'Forma de pago (efectivo/transferencia)', ejemplo: 'efectivo' },
  { clave: 'observacion', titulo: 'Observación', ejemplo: '' },
] as const

/** Convierte las filas del Excel de historial (sin encabezado) a lo que espera POST /importacion/historial. */
export function convertirHistorial(filas: Row[]) {
  return filas
    .filter((f) => f.some((c) => texto(c) !== undefined))
    .map((f) => {
      const v = (clave: (typeof COLUMNAS_HISTORIAL)[number]['clave']) =>
        f[COLUMNAS_HISTORIAL.findIndex((c) => c.clave === clave)] ?? null
      const cedula = texto(v('cedula'))
      const forma = texto(v('formaPago'))?.toUpperCase()
      return {
        numeroCredito: Number(texto(v('numeroCredito')) ?? 0),
        cedula: cedula?.padStart(10, '0'),
        fecha: fechaIso(v('fecha')) ?? '',
        monto: decimal(v('monto')) ?? '',
        recibo: texto(v('recibo')),
        formaPago: forma === 'TRANSFERENCIA' ? ('TRANSFERENCIA' as const) : forma ? ('EFECTIVO' as const) : undefined,
        observacion: texto(v('observacion')),
      }
    })
}

export type FilaHistorial = ReturnType<typeof convertirHistorial>[number]

/** Parte el historial en envíos de hasta `maximo` filas sin separar los pagos de un mismo crédito. */
export function lotesPorCredito(filas: FilaHistorial[], maximo = 2000) {
  const grupos = new Map<number, { fila: FilaHistorial; indice: number }[]>()
  filas.forEach((fila, indice) => grupos.set(fila.numeroCredito, [...(grupos.get(fila.numeroCredito) ?? []), { fila, indice }]))
  const lotes: { fila: FilaHistorial; indice: number }[][] = [[]]
  for (const grupo of grupos.values()) {
    if (lotes[lotes.length - 1].length + grupo.length > maximo) lotes.push([])
    lotes[lotes.length - 1].push(...grupo)
  }
  return lotes.filter((l) => l.length)
}
