import { ExpandLess, ExpandMore, Print } from '@mui/icons-material'
import {
  Alert,
  Box,
  Button,
  Collapse,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  IconButton,
  Paper,
  Stack,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableRow,
  TextField,
  Typography,
} from '@mui/material'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { Fragment, useState } from 'react'
import { Link } from 'react-router'
import { api, type Abono } from '../api'
import { MensajeError, useAviso } from '../comun'
import { dinero, fechaHora, hoy, nombreCompleto } from '../formato'
import { AnularAbono } from './Cartilla'

interface AbonoCuadre extends Abono {
  creditoId: string
  credito: { numero: number; cliente: { nombres: string; apellidos: string } }
}
interface FilaCuadre {
  cobrador: { id: string; nombre: string; prefijoRecibo: string; ruta: string | null }
  cantidadAbonos: number
  totalEfectivo: string
  totalTransferencia: string
  entrega: { efectivoEntregado: string; diferencia: string; observacion: string | null; recibidoPor: { nombre: string } } | null
  abonos: AbonoCuadre[]
}
interface Cuadre {
  fecha: string
  filas: FilaCuadre[]
  oficina: { cantidadAbonos: number; totalEfectivo: string; totalTransferencia: string; abonos: AbonoCuadre[] }
  creditosConVariosCobradores: string[]
}

export function Caja() {
  const [dia, setDia] = useState(hoy())
  const [abierto, setAbierto] = useState<string | null>(null)
  const [entregando, setEntregando] = useState<FilaCuadre | null>(null)
  const [anulando, setAnulando] = useState<Abono | null>(null)
  const qc = useQueryClient()
  const { data, error } = useQuery({ queryKey: ['cuadre', dia], queryFn: () => api<Cuadre>(`/caja/cuadre?fecha=${dia}`) })
  const refrescar = () => qc.invalidateQueries({ queryKey: ['cuadre', dia] })

  const totalEfectivo = (data?.filas.reduce((s, f) => s + Number(f.totalEfectivo), 0) ?? 0) + Number(data?.oficina.totalEfectivo ?? 0)
  const totalTransf = (data?.filas.reduce((s, f) => s + Number(f.totalTransferencia), 0) ?? 0) + Number(data?.oficina.totalTransferencia ?? 0)

  return (
    <>
      <Stack direction="row" sx={{ justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
        <Typography variant="h5">Cuadre de caja</Typography>
        <Stack direction="row" spacing={1}>
          <TextField type="date" size="small" value={dia} onChange={(e) => setDia(e.target.value)} />
          <Button startIcon={<Print />} onClick={() => window.print()} className="no-imprimir">
            Imprimir
          </Button>
        </Stack>
      </Stack>
      <MensajeError error={error} />
      {!!data?.creditosConVariosCobradores.length && (
        <Alert severity="warning" sx={{ mb: 2 }}>
          {data.creditosConVariosCobradores.length} crédito(s) recibieron abonos de más de un cobrador este día. Revise los resaltados.
        </Alert>
      )}
      <Paper>
        <Table size="small">
          <TableHead>
            <TableRow>
              <TableCell />
              <TableCell>Cobrador</TableCell>
              <TableCell align="right">Abonos</TableCell>
              <TableCell align="right">Efectivo cobrado</TableCell>
              <TableCell align="right">Transferencias</TableCell>
              <TableCell align="right">Entregado</TableCell>
              <TableCell align="right">Diferencia</TableCell>
              <TableCell className="no-imprimir" />
            </TableRow>
          </TableHead>
          <TableBody>
            {data?.filas.map((f) => (
              <Fragment key={f.cobrador.id}>
                <TableRow hover>
                  <TableCell padding="checkbox">
                    <IconButton size="small" onClick={() => setAbierto(abierto === f.cobrador.id ? null : f.cobrador.id)} aria-label="Ver abonos">
                      {abierto === f.cobrador.id ? <ExpandLess /> : <ExpandMore />}
                    </IconButton>
                  </TableCell>
                  <TableCell>
                    {f.cobrador.nombre} ({f.cobrador.prefijoRecibo})
                    <Typography variant="caption" sx={{ display: 'block' }} color="text.secondary">
                      {f.cobrador.ruta}
                    </Typography>
                  </TableCell>
                  <TableCell align="right">{f.cantidadAbonos}</TableCell>
                  <TableCell align="right">{dinero(f.totalEfectivo)}</TableCell>
                  <TableCell align="right">{dinero(f.totalTransferencia)}</TableCell>
                  <TableCell align="right">{f.entrega ? dinero(f.entrega.efectivoEntregado) : '—'}</TableCell>
                  <TableCell align="right">
                    {f.entrega && (
                      <Box component="span" sx={{ color: Number(f.entrega.diferencia) < 0 ? 'error.main' : Number(f.entrega.diferencia) > 0 ? 'warning.main' : 'success.main', fontWeight: 600 }}>
                        {dinero(f.entrega.diferencia)}
                      </Box>
                    )}
                  </TableCell>
                  <TableCell className="no-imprimir">
                    {!f.entrega && f.cantidadAbonos > 0 && (
                      <Button size="small" variant="outlined" onClick={() => setEntregando(f)}>
                        Registrar entrega
                      </Button>
                    )}
                  </TableCell>
                </TableRow>
                <TableRow>
                  <TableCell colSpan={8} sx={{ py: 0, borderBottom: abierto === f.cobrador.id ? undefined : 'none' }}>
                    <Collapse in={abierto === f.cobrador.id} unmountOnExit>
                      <Table size="small" sx={{ my: 1 }}>
                        <TableBody>
                          {f.abonos.map((a) => (
                            <TableRow key={a.id} sx={{ bgcolor: data.creditosConVariosCobradores.includes(a.creditoId) ? 'warning.light' : undefined }}>
                              <TableCell>{fechaHora(a.fechaHora)}</TableCell>
                              <TableCell>{a.numeroRecibo}</TableCell>
                              <TableCell>
                                <Link to={`/creditos/${a.creditoId}`}>
                                  N.º {a.credito.numero} · {nombreCompleto(a.credito.cliente)}
                                </Link>
                              </TableCell>
                              <TableCell>{a.formaPago === 'EFECTIVO' ? 'Efectivo' : 'Transferencia'}</TableCell>
                              <TableCell align="right">{dinero(a.monto)}</TableCell>
                              <TableCell className="no-imprimir">
                                <Button size="small" color="error" onClick={() => setAnulando(a)}>
                                  Anular
                                </Button>
                              </TableCell>
                            </TableRow>
                          ))}
                          {f.abonos.length === 0 && (
                            <TableRow>
                              <TableCell>Sin abonos este día</TableCell>
                            </TableRow>
                          )}
                        </TableBody>
                      </Table>
                    </Collapse>
                  </TableCell>
                </TableRow>
              </Fragment>
            ))}
            {!!data?.oficina.cantidadAbonos && (
              <TableRow>
                <TableCell />
                <TableCell>
                  Pagos en oficina
                  <Typography variant="caption" sx={{ display: 'block' }} color="text.secondary">
                    Registrados por la secretaría
                  </Typography>
                </TableCell>
                <TableCell align="right">{data.oficina.cantidadAbonos}</TableCell>
                <TableCell align="right">{dinero(data.oficina.totalEfectivo)}</TableCell>
                <TableCell align="right">{dinero(data.oficina.totalTransferencia)}</TableCell>
                <TableCell colSpan={3} />
              </TableRow>
            )}
            <TableRow>
              <TableCell />
              <TableCell>
                <b>Total</b>
              </TableCell>
              <TableCell align="right">{(data?.filas.reduce((s, f) => s + f.cantidadAbonos, 0) ?? 0) + (data?.oficina.cantidadAbonos ?? 0)}</TableCell>
              <TableCell align="right">
                <b>{dinero(totalEfectivo)}</b>
              </TableCell>
              <TableCell align="right">
                <b>{dinero(totalTransf)}</b>
              </TableCell>
              <TableCell colSpan={3} />
            </TableRow>
          </TableBody>
        </Table>
      </Paper>
      {entregando && <RegistrarEntrega fila={entregando} dia={dia} onCerrar={() => setEntregando(null)} onHecho={refrescar} />}
      {anulando && <AnularAbono abono={anulando} onCerrar={() => setAnulando(null)} onHecho={refrescar} />}
    </>
  )
}

function RegistrarEntrega({ fila, dia, onCerrar, onHecho }: { fila: FilaCuadre; dia: string; onCerrar: () => void; onHecho: () => void }) {
  const aviso = useAviso()
  const [monto, setMonto] = useState(fila.totalEfectivo)
  const [observacion, setObservacion] = useState('')
  const diferencia = Number(monto || 0) - Number(fila.totalEfectivo)
  const guardar = useMutation({
    mutationFn: () =>
      api('/caja/entregas', {
        cuerpo: { cobradorId: fila.cobrador.id, fecha: dia, efectivoEntregado: Number(monto).toFixed(2), observacion: observacion || undefined },
      }),
    onSuccess: () => {
      aviso('Entrega registrada')
      onHecho()
      onCerrar()
    },
  })
  return (
    <Dialog open onClose={onCerrar} maxWidth="xs" fullWidth>
      <DialogTitle>Entrega de {fila.cobrador.nombre}</DialogTitle>
      <DialogContent>
        <Typography gutterBottom>Efectivo cobrado según la app: {dinero(fila.totalEfectivo)}</Typography>
        <TextField type="number" label="Efectivo entregado" value={monto} onChange={(e) => setMonto(e.target.value)} fullWidth sx={{ my: 1 }} />
        {diferencia !== 0 && (
          <Alert severity={diferencia < 0 ? 'error' : 'warning'}>
            {diferencia < 0 ? 'Falta' : 'Sobra'} {dinero(Math.abs(diferencia))}
          </Alert>
        )}
        <TextField label="Observación" value={observacion} onChange={(e) => setObservacion(e.target.value)} fullWidth sx={{ mt: 1 }} />
        <MensajeError error={guardar.error} />
      </DialogContent>
      <DialogActions>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button variant="contained" disabled={monto === '' || guardar.isPending} onClick={() => guardar.mutate()}>
          Registrar
        </Button>
      </DialogActions>
    </Dialog>
  )
}
