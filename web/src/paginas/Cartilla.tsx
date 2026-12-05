import { Print } from '@mui/icons-material'
import {
  Box,
  Button,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  MenuItem,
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
import { useState, type ReactNode } from 'react'
import { useParams } from 'react-router'
import { api, type Abono, type Cartilla as TCartilla, type Frecuencia } from '../api'
import { EstadoChip, MensajeError, useAviso } from '../comun'
import { dinero, fecha, fechaHora, FRECUENCIAS, hoy, nombreCompleto } from '../formato'

const Dato = ({ titulo, children }: { titulo: string; children: ReactNode }) => (
  <Box>
    <Typography variant="caption" color="text.secondary">
      {titulo}
    </Typography>
    <Typography>{children}</Typography>
  </Box>
)

export function Cartilla() {
  const { id } = useParams()
  const qc = useQueryClient()
  const aviso = useAviso()
  const [anulando, setAnulando] = useState<Abono | null>(null)
  const [cobrando, setCobrando] = useState(false)
  const { data: c, error } = useQuery({ queryKey: ['credito', id], queryFn: () => api<TCartilla>(`/creditos/${id}`) })
  const refrescar = () => {
    qc.invalidateQueries({ queryKey: ['credito', id] })
    qc.invalidateQueries({ queryKey: ['creditos'] })
  }
  const frecuencia = useMutation({
    mutationFn: (fr: Frecuencia) => api(`/creditos/${id}/frecuencia`, { metodo: 'PATCH', cuerpo: { frecuencia: fr } }),
    onSuccess: () => (refrescar(), aviso('Frecuencia actualizada')),
  })

  if (error) return <MensajeError error={error} />
  if (!c) return null
  const abierto = c.estado === 'VIGENTE' || c.estado === 'EN_MORA'

  return (
    <>
      <Stack direction="row" sx={{ justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
        <Typography variant="h5">
          Cartilla N.º {c.numero} <EstadoChip estado={c.estado} />
        </Typography>
        <Stack direction="row" spacing={1} className="no-imprimir">
          {abierto && (
            <Button variant="contained" onClick={() => setCobrando(true)}>
              Registrar abono en oficina
            </Button>
          )}
          <Button startIcon={<Print />} onClick={() => window.print()}>
            Imprimir
          </Button>
        </Stack>
      </Stack>

      <Paper sx={{ p: 2, mb: 2 }}>
        <Stack direction="row" spacing={4} useFlexGap sx={{ flexWrap: 'wrap' }}>
          <Dato titulo="Cliente">{nombreCompleto(c.cliente)}</Dato>
          <Dato titulo="Cédula">{c.cliente.cedula}</Dato>
          <Dato titulo="Teléfono">{c.cliente.telefono ?? '—'}</Dato>
          <Dato titulo="Dirección">
            {c.cliente.direccion}
            {c.cliente.referencia && ` (${c.cliente.referencia})`}
          </Dato>
          <Dato titulo="Ruta / sector">
            {c.cliente.sector.ruta.nombre} · {c.cliente.sector.nombre}
          </Dato>
        </Stack>
        <Stack direction="row" spacing={4} useFlexGap sx={{ flexWrap: 'wrap', mt: 2 }}>
          <Dato titulo="Fecha del crédito">{fecha(c.fechaCredito)}</Dato>
          <Dato titulo="Plan">
            {c.plazo} × {dinero(c.valorCuotaMensual)}
          </Dato>
          <Dato titulo="Entrada">{dinero(c.entrada)}</Dato>
          <Dato titulo="Total">{dinero(c.montoTotal)}</Dato>
          <Dato titulo="Saldo">
            <b>{dinero(c.saldo)}</b>
          </Dato>
          <Dato titulo="Por visita">{dinero(c.resumen.valorPorVisita)}</Dato>
          <Dato titulo="Falta este mes">{dinero(c.resumen.faltaMesActual)}</Dato>
          <Dato titulo="Atrasado">
            <Box component="span" sx={{ color: Number(c.resumen.atrasado) > 0 ? 'error.main' : undefined }}>
              {dinero(c.resumen.atrasado)}
            </Box>
          </Dato>
          <Box>
            <TextField
              select
              size="small"
              label="Frecuencia"
              value={c.frecuencia}
              disabled={!abierto || frecuencia.isPending}
              onChange={(e) => frecuencia.mutate(e.target.value as Frecuencia)}
            >
              {FRECUENCIAS.map((f) => (
                <MenuItem key={f.valor} value={f.valor}>
                  {f.texto}
                </MenuItem>
              ))}
            </TextField>
          </Box>
        </Stack>
      </Paper>

      <Typography variant="h6">Artículos</Typography>
      <Paper sx={{ mb: 2 }}>
        <Table size="small">
          <TableHead>
            <TableRow>
              <TableCell>Artículo</TableCell>
              <TableCell>Marca</TableCell>
              <TableCell>Modelo</TableCell>
              <TableCell>Serie</TableCell>
              <TableCell align="right">Precio</TableCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {c.detalles.map((d) => (
              <TableRow key={d.id}>
                <TableCell>{d.articulo.descripcion}</TableCell>
                <TableCell>{d.articulo.marca}</TableCell>
                <TableCell>{d.articulo.modelo}</TableCell>
                <TableCell>{d.serie}</TableCell>
                <TableCell align="right">{dinero(d.precio)}</TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </Paper>

      <Stack direction={{ xs: 'column', lg: 'row' }} spacing={2}>
        <Box sx={{ flex: 1 }}>
          <Typography variant="h6">Cuotas</Typography>
          <Paper>
            <Table size="small">
              <TableHead>
                <TableRow>
                  <TableCell>N.º</TableCell>
                  <TableCell>Vence</TableCell>
                  <TableCell align="right">Valor</TableCell>
                  <TableCell align="right">Pagado</TableCell>
                  <TableCell>Estado</TableCell>
                </TableRow>
              </TableHead>
              <TableBody>
                {c.cuotas.map((q) => (
                  <TableRow key={q.id}>
                    <TableCell>{q.numero}</TableCell>
                    <TableCell>{fecha(q.fechaVencimiento)}</TableCell>
                    <TableCell align="right">{dinero(q.valor)}</TableCell>
                    <TableCell align="right">{dinero(q.valorPagado)}</TableCell>
                    <TableCell>
                      <EstadoChip estado={q.estado} />
                    </TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </Paper>
        </Box>
        <Box sx={{ flex: 1.4 }}>
          <Typography variant="h6">Abonos</Typography>
          <Paper>
            <Table size="small">
              <TableHead>
                <TableRow>
                  <TableCell>Fecha</TableCell>
                  <TableCell>Recibo</TableCell>
                  <TableCell align="right">Monto</TableCell>
                  <TableCell>Forma</TableCell>
                  <TableCell>Estado</TableCell>
                  <TableCell className="no-imprimir" />
                </TableRow>
              </TableHead>
              <TableBody>
                {c.abonos.map((a) => (
                  <TableRow key={a.id} sx={{ opacity: a.estado === 'ANULADO' ? 0.6 : 1 }}>
                    <TableCell>{fechaHora(a.fechaHora)}</TableCell>
                    <TableCell>
                      {a.numeroRecibo}
                      {(a.observacion || a.motivoAnulacion) && (
                        <Typography variant="caption" sx={{ display: 'block' }} color="text.secondary">
                          {a.motivoAnulacion ? `Anulado: ${a.motivoAnulacion}` : a.observacion}
                        </Typography>
                      )}
                    </TableCell>
                    <TableCell align="right">{dinero(a.monto)}</TableCell>
                    <TableCell>{a.formaPago === 'EFECTIVO' ? 'Efectivo' : 'Transferencia'}</TableCell>
                    <TableCell>
                      <EstadoChip estado={a.estado} />
                    </TableCell>
                    <TableCell className="no-imprimir">
                      {a.estado === 'REGISTRADO' && (
                        <Button size="small" color="error" onClick={() => setAnulando(a)}>
                          Anular
                        </Button>
                      )}
                    </TableCell>
                  </TableRow>
                ))}
                {c.abonos.length === 0 && (
                  <TableRow>
                    <TableCell colSpan={6}>Sin abonos todavía</TableCell>
                  </TableRow>
                )}
              </TableBody>
            </Table>
          </Paper>
          {c.visitas.length > 0 && (
            <>
              <Typography variant="h6" sx={{ mt: 2 }}>
                Visitas
              </Typography>
              <Paper>
                <Table size="small">
                  <TableBody>
                    {c.visitas.map((v) => (
                      <TableRow key={v.id}>
                        <TableCell>{fechaHora(v.fechaHora)}</TableCell>
                        <TableCell>{v.resultado.replace('_', ' ').toLowerCase()}</TableCell>
                        <TableCell>
                          {v.observacion}
                          {v.fechaPromesa && ` · promete pagar el ${fecha(v.fechaPromesa)}`}
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </Paper>
            </>
          )}
        </Box>
      </Stack>
      {anulando && <AnularAbono abono={anulando} onCerrar={() => setAnulando(null)} onHecho={refrescar} />}
      {cobrando && <AbonoOficina creditoId={c.id} saldo={c.saldo} onCerrar={() => setCobrando(false)} onHecho={refrescar} />}
    </>
  )
}

export function AnularAbono({ abono, onCerrar, onHecho }: { abono: Abono; onCerrar: () => void; onHecho: () => void }) {
  const aviso = useAviso()
  const [motivo, setMotivo] = useState('')
  const anular = useMutation({
    mutationFn: () => api(`/abonos/${abono.id}/anular`, { cuerpo: { motivo } }),
    onSuccess: () => {
      aviso('Abono anulado')
      onHecho()
      onCerrar()
    },
  })
  return (
    <Dialog open onClose={onCerrar} maxWidth="xs" fullWidth>
      <DialogTitle>Anular abono {abono.numeroRecibo}</DialogTitle>
      <DialogContent>
        <Typography gutterBottom>
          Se anulará el abono de {dinero(abono.monto)} y el saldo del crédito volverá a subir. Queda registrado quién lo anuló.
        </Typography>
        <TextField label="Motivo" value={motivo} onChange={(e) => setMotivo(e.target.value)} fullWidth multiline autoFocus />
        <MensajeError error={anular.error} />
      </DialogContent>
      <DialogActions>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button color="error" variant="contained" disabled={motivo.trim().length < 5 || anular.isPending} onClick={() => anular.mutate()}>
          Anular
        </Button>
      </DialogActions>
    </Dialog>
  )
}

function AbonoOficina({ creditoId, saldo, onCerrar, onHecho }: { creditoId: string; saldo: string; onCerrar: () => void; onHecho: () => void }) {
  const aviso = useAviso()
  const [monto, setMonto] = useState('')
  const [formaPago, setFormaPago] = useState<'EFECTIVO' | 'TRANSFERENCIA'>('EFECTIVO')
  const [observacion, setObservacion] = useState('')
  const registrar = useMutation({
    mutationFn: () =>
      api('/abonos', {
        cuerpo: {
          id: crypto.randomUUID(),
          creditoId,
          monto: Number(monto).toFixed(2),
          formaPago,
          fechaHora: new Date().toISOString(),
          observacion: observacion || `Pago en oficina ${hoy()}`,
        },
      }),
    onSuccess: () => {
      aviso('Abono registrado')
      onHecho()
      onCerrar()
    },
  })
  return (
    <Dialog open onClose={onCerrar} maxWidth="xs" fullWidth>
      <DialogTitle>Abono en oficina</DialogTitle>
      <DialogContent>
        <Stack spacing={2} sx={{ mt: 1 }}>
          <TextField type="number" label={`Monto (saldo ${dinero(saldo)})`} value={monto} onChange={(e) => setMonto(e.target.value)} autoFocus />
          <TextField select label="Forma de pago" value={formaPago} onChange={(e) => setFormaPago(e.target.value as typeof formaPago)}>
            <MenuItem value="EFECTIVO">Efectivo</MenuItem>
            <MenuItem value="TRANSFERENCIA">Transferencia</MenuItem>
          </TextField>
          <TextField label="Observación" value={observacion} onChange={(e) => setObservacion(e.target.value)} />
        </Stack>
        <MensajeError error={registrar.error} />
      </DialogContent>
      <DialogActions>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button variant="contained" disabled={!(Number(monto) > 0) || registrar.isPending} onClick={() => registrar.mutate()}>
          Registrar
        </Button>
      </DialogActions>
    </Dialog>
  )
}
