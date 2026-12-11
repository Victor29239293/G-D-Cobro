import { Download, UploadFile } from '@mui/icons-material'
import {
  Alert,
  Button,
  Paper,
  Stack,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableRow,
  Typography,
} from '@mui/material'
import { useMutation } from '@tanstack/react-query'
import { useState } from 'react'
import { readSheet } from 'read-excel-file/browser'
import writeExcelFile from 'write-excel-file/browser'
import { api } from '../api'
import { Encabezado, MensajeError } from '../comun'
import { dinero } from '../formato'
import { COLUMNAS, convertirFilas } from '../importacion'

interface Resultado {
  total: number
  correctas: number
  errores: { fila: number; error: string }[]
}

export function Importar() {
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
      <Encabezado titulo="Carga inicial desde Excel" detalle="Para pasar las cartillas de papel al sistema, una sola vez." />
      <Paper sx={{ p: 3, mb: 2 }}>
        <Typography gutterBottom>
          Llene una fila por cada crédito vigente de las cartillas de papel, con el <b>saldo actual</b> (no hace falta el historial). Lo
          ya pagado se registra como un abono de migración y las cuotas quedan al día. Las rutas deben existir; los sectores, clientes y
          artículos que falten se crean solos.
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
