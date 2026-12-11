import { Download, UploadFile } from '@mui/icons-material'
import {
  Alert,
  Button,
  Paper,
  Stack,
  Tab,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableRow,
  Tabs,
  Typography,
} from '@mui/material'
import { useMutation } from '@tanstack/react-query'
import { useState } from 'react'
import { readSheet } from 'read-excel-file/browser'
import writeExcelFile from 'write-excel-file/browser'
import { api } from '../api'
import { Encabezado, MensajeError } from '../comun'
import { dinero } from '../formato'
import { COLUMNAS, COLUMNAS_HISTORIAL, convertirFilas, convertirHistorial, lotesPorCredito, type FilaHistorial } from '../importacion'

interface Resultado {
  total: number
  correctas: number
  errores: { fila: number; error: string }[]
}

export function Importar() {
  const [pestana, setPestana] = useState(0)
  return (
    <>
      <Encabezado titulo="Carga desde Excel" detalle="Para pasar las cartillas de papel al sistema." />
      <Tabs value={pestana} onChange={(_, v: number) => setPestana(v)} sx={{ mb: 2, borderBottom: 1, borderColor: 'divider' }}>
        <Tab label="1. Créditos y saldos" />
        <Tab label="2. Historial de pagos" />
      </Tabs>
      {pestana === 0 ? <CargaCreditos /> : <CargaHistorial />}
    </>
  )
}

function CargaCreditos() {
  const [filas, setFilas] = useState<ReturnType<typeof convertirFilas>>([])
  const [nombre, setNombre] = useState('')
  const [errorArchivo, setErrorArchivo] = useState<unknown>(null)
  const [simulado, setSimulado] = useState<Resultado | null>(null)
  const enviar = useMutation({
    mutationFn: (simular: boolean) => api<Resultado>('/importacion/creditos', { cuerpo: { filas, simular } }),
    onSuccess: (r, simular) => (simular ? setSimulado(r) : setSimulado(null)),
  })

  const descargarPlantilla = () =>
    writeExcelFile([COLUMNAS.map((c) => c.titulo), COLUMNAS.map((c) => c.ejemplo)]).toFile('plantilla-carga-inicial.xlsx')

  const leer = async (archivo: File) => {
    setErrorArchivo(null)
    setSimulado(null)
    enviar.reset()
    try {
      const [, ...datos] = await readSheet(archivo)
      setFilas(convertirFilas(datos))
      setNombre(archivo.name)
    } catch (e) {
      setErrorArchivo(new Error(`No se pudo leer el archivo: ${(e as Error).message}`))
    }
  }

  const final = enviar.data && !enviar.variables ? enviar.data : null

  return (
    <>
      <Paper sx={{ p: 3, mb: 2 }}>
        <Typography gutterBottom>
          Llene una fila por cada crédito vigente de las cartillas de papel, con el <b>saldo actual</b>. Lo ya pagado se registra como un
          abono de migración y las cuotas quedan al día; después puede detallarlo en <b>Historial de pagos</b>. Las rutas deben existir;
          los sectores, clientes y artículos que falten se crean solos.
        </Typography>
        <Stack direction="row" spacing={2} sx={{ mt: 2 }}>
          <Button startIcon={<Download />} onClick={descargarPlantilla}>
            Descargar plantilla
          </Button>
          <Button variant="outlined" component="label" startIcon={<UploadFile />}>
            Elegir archivo Excel
            <input hidden type="file" accept=".xlsx" onChange={(e) => e.target.files?.[0] && leer(e.target.files[0])} />
          </Button>
        </Stack>
        <MensajeError error={errorArchivo} />
      </Paper>

      {filas.length > 0 && (
        <Paper sx={{ p: 3 }}>
          <Typography variant="h6">
            {nombre}: {filas.length} créditos
          </Typography>
          <Table size="small" sx={{ my: 2 }}>
            <TableHead>
              <TableRow>
                <TableCell>Fila</TableCell>
                <TableCell>Cliente</TableCell>
                <TableCell>Ruta / sector</TableCell>
                <TableCell>Artículo</TableCell>
                <TableCell>Plan</TableCell>
                <TableCell align="right">Saldo</TableCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {filas.slice(0, 10).map((f, i) => (
                <TableRow key={i}>
                  <TableCell>{i + 2}</TableCell>
                  <TableCell>
                    {f.apellidos} {f.nombres} · {f.cedula}
                  </TableCell>
                  <TableCell>
                    {f.ruta} · {f.sector}
                  </TableCell>
                  <TableCell>{[f.articulo, f.marca, f.modelo].filter(Boolean).join(' ')}</TableCell>
                  <TableCell>
                    {f.plazo} × {dinero(f.cuotaMensual)} {f.frecuencia.toLowerCase()}
                  </TableCell>
                  <TableCell align="right">{dinero(f.saldoActual)}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
          {filas.length > 10 && <Typography variant="body2">… y {filas.length - 10} más</Typography>}

          {simulado && (
            <Alert severity={simulado.errores.length ? 'warning' : 'success'} sx={{ my: 2 }}>
              Revisión: {simulado.correctas} de {simulado.total} filas están bien.
              {simulado.errores.map((e) => (
                <div key={e.fila}>
                  Fila {e.fila}: {e.error}
                </div>
              ))}
            </Alert>
          )}
          {final && (
            <Alert severity={final.errores.length ? 'warning' : 'success'} sx={{ my: 2 }}>
              Se importaron {final.correctas} de {final.total} créditos.
              {final.errores.map((e) => (
                <div key={e.fila}>
                  Fila {e.fila}: {e.error}
                </div>
              ))}
            </Alert>
          )}
          <MensajeError error={enviar.error} />
          <Stack direction="row" spacing={2}>
            <Button variant="outlined" disabled={enviar.isPending} onClick={() => enviar.mutate(true)}>
              1. Revisar sin guardar
            </Button>
            <Button variant="contained" disabled={enviar.isPending || !simulado || !!final} onClick={() => enviar.mutate(false)}>
              2. Importar {simulado ? simulado.correctas : ''} créditos
            </Button>
          </Stack>
        </Paper>
      )}
    </>
  )
}

interface ResultadoHistorial {
  total: number
  correctas: number
  duplicadas: number
  creditos: number
  errores: { fila: number; creditoNumero: number; error: string }[]
}

function CargaHistorial() {
  const [filas, setFilas] = useState<FilaHistorial[]>([])
  const [nombre, setNombre] = useState('')
  const [errorArchivo, setErrorArchivo] = useState<unknown>(null)
  const [simulado, setSimulado] = useState<ResultadoHistorial | null>(null)
  const [avance, setAvance] = useState('')
  const enviar = useMutation({
    // Se envía en lotes sin separar los pagos de un crédito; los números de fila vuelven a los del Excel.
    mutationFn: async (simular: boolean) => {
      const total: ResultadoHistorial = { total: 0, correctas: 0, duplicadas: 0, creditos: 0, errores: [] }
      const lotes = lotesPorCredito(filas)
      for (const [i, lote] of lotes.entries()) {
        if (lotes.length > 1) setAvance(`Enviando parte ${i + 1} de ${lotes.length}…`)
        const r = await api<ResultadoHistorial>('/importacion/historial', { cuerpo: { simular, filas: lote.map((l) => l.fila) } })
        total.total += r.total
        total.correctas += r.correctas
        total.duplicadas += r.duplicadas
        total.creditos += r.creditos
        total.errores.push(...r.errores.map((e) => ({ ...e, fila: lote[e.fila - 2].indice + 2 })))
      }
      total.errores.sort((a, b) => a.fila - b.fila)
      return total
    },
    onSuccess: (r, simular) => (simular ? setSimulado(r) : setSimulado(null)),
    onSettled: () => setAvance(''),
  })

  const descargarPlantilla = () =>
    writeExcelFile([COLUMNAS_HISTORIAL.map((c) => c.titulo), COLUMNAS_HISTORIAL.map((c) => c.ejemplo)]).toFile(
      'plantilla-historial-pagos.xlsx',
    )

  const leer = async (archivo: File) => {
    setErrorArchivo(null)
    setSimulado(null)
    enviar.reset()
    try {
      const [, ...datos] = await readSheet(archivo)
      setFilas(convertirHistorial(datos))
      setNombre(archivo.name)
    } catch (e) {
      setErrorArchivo(new Error(`No se pudo leer el archivo: ${(e as Error).message}`))
    }
  }

  const final = enviar.data && !enviar.variables ? enviar.data : null
  const creditos = new Set(filas.map((f) => f.numeroCredito)).size
  const suma = filas.reduce((s, f) => s + Number(f.monto || 0), 0)

  const resumen = (r: ResultadoHistorial, guardado: boolean) => (
    <Alert severity={r.errores.length ? 'warning' : 'success'} sx={{ my: 2 }}>
      {guardado ? 'Se registraron' : 'Revisión:'} {r.correctas} pagos nuevos de {r.total}
      {r.duplicadas > 0 && ` (${r.duplicadas} ya estaban registrados y se omiten)`}.
      {r.errores.length > 0 && ' Los créditos con errores no se tocan:'}
      {r.errores.map((e) => (
        <div key={e.fila}>
          Fila {e.fila} (crédito {e.creditoNumero}): {e.error}
        </div>
      ))}
    </Alert>
  )

  return (
    <>
      <Paper sx={{ p: 3, mb: 2 }}>
        <Typography gutterBottom>
          Llene una fila por cada <b>pago anotado en la cartilla</b>, con el número de cartilla del crédito. Primero cargue los créditos
          en la pestaña anterior. Los pagos reemplazan al abono de migración y el saldo no cambia: si el historial suma menos de lo que la
          cartilla daba por pagado, la diferencia queda como "pagos sin detalle"; si suma más, el crédito se rechaza para que lo revise.
        </Typography>
        <Typography variant="body2" color="text.secondary" gutterBottom>
          Puede subir el archivo varias veces: los pagos que ya estén registrados (mismo recibo, o misma fecha y orden si no tiene recibo)
          se reconocen y no se duplican.
        </Typography>
        <Stack direction="row" spacing={2} sx={{ mt: 2 }}>
          <Button startIcon={<Download />} onClick={descargarPlantilla}>
            Descargar plantilla
          </Button>
          <Button variant="outlined" component="label" startIcon={<UploadFile />}>
            Elegir archivo Excel
            <input hidden type="file" accept=".xlsx" onChange={(e) => e.target.files?.[0] && leer(e.target.files[0])} />
          </Button>
        </Stack>
        <MensajeError error={errorArchivo} />
      </Paper>

      {filas.length > 0 && (
        <Paper sx={{ p: 3 }}>
          <Typography variant="h6">
            {nombre}: {filas.length} pagos de {creditos} créditos · {dinero(suma.toFixed(2))}
          </Typography>
          <Table size="small" sx={{ my: 2 }}>
            <TableHead>
              <TableRow>
                <TableCell>Fila</TableCell>
                <TableCell>Cartilla</TableCell>
                <TableCell>Fecha</TableCell>
                <TableCell>Recibo</TableCell>
                <TableCell>Forma de pago</TableCell>
                <TableCell align="right">Monto</TableCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {filas.slice(0, 10).map((f, i) => (
                <TableRow key={i}>
                  <TableCell>{i + 2}</TableCell>
                  <TableCell>{f.numeroCredito}</TableCell>
                  <TableCell>{f.fecha}</TableCell>
                  <TableCell>{f.recibo ?? '—'}</TableCell>
                  <TableCell>{(f.formaPago ?? 'EFECTIVO').toLowerCase()}</TableCell>
                  <TableCell align="right">{dinero(f.monto)}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
          {filas.length > 10 && <Typography variant="body2">… y {filas.length - 10} más</Typography>}

          {simulado && resumen(simulado, false)}
          {final && resumen(final, true)}
          {avance && (
            <Typography variant="body2" sx={{ my: 1 }}>
              {avance}
            </Typography>
          )}
          <MensajeError error={enviar.error} />
          <Stack direction="row" spacing={2}>
            <Button variant="outlined" disabled={enviar.isPending} onClick={() => enviar.mutate(true)}>
              1. Revisar sin guardar
            </Button>
            <Button variant="contained" disabled={enviar.isPending || !simulado || !!final} onClick={() => enviar.mutate(false)}>
              2. Registrar {simulado ? simulado.correctas : ''} pagos
            </Button>
          </Stack>
        </Paper>
      )}
    </>
  )
}
