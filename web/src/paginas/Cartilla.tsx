import { Payments, Print } from '@mui/icons-material'
import {
  Box,
  Button,
  Chip,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  InputAdornment,
  MenuItem,
  Paper,
  Stack,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableRow,
  TextField,
  ToggleButton,
  ToggleButtonGroup,
  Typography,
} from '@mui/material'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { useState, type ReactNode } from 'react'
import { Link, useParams } from 'react-router'
import { api, type Abono, type Cartilla as TCartilla, type Frecuencia } from '../api'
import { Encabezado, EstadoChip, FilaVacia, MensajeError, useAviso } from '../comun'
import { dinero, fecha, fechaHora, FRECUENCIAS, hoy, nombreCompleto } from '../formato'

const Dato = ({ titulo, children }: { titulo: string; children: ReactNode }) => (
  <Box>
    <Typography variant="caption" color="text.secondary" component="p">
      {titulo}
    </Typography>
    <Typography variant="body2" sx={{ fontWeight: 500 }}>
      {children}
    </Typography>
  </Box>
)

/** Cifra de la franja superior: lo que decide cuánto cobrar. */
const Cifra = ({ titulo, valor, color, fuerte }: { titulo: string; valor: string; color?: string; fuerte?: boolean }) => (
  <Box sx={{ minWidth: { sm: 140 } }}>
    <Typography variant="body2" color="text.secondary">
      {titulo}
    </Typography>
    <Typography sx={{ fontSize: fuerte ? '1.75rem' : '1.25rem', fontWeight: 650, fontVariantNumeric: 'tabular-nums', color, letterSpacing: '-0.01em' }}>
      {valor}
    </Typography>
  </Box>
)

const Seccion = ({ children }: { children: ReactNode }) => (
  <Typography variant="h6" component="h2" sx={{ mt: 4, mb: 1.5 }}>
    {children}
  </Typography>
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
  const atrasado = Number(c.resumen.atrasado)
  const pagadas = c.cuotas.filter((q) => q.estado === 'PAGADA').length

  return (
    <>
      <Typography variant="body2" className="no-imprimir" sx={{ mb: 1 }}>
        <Link to="/creditos">← Créditos</Link>
      </Typography>
      <Encabezado
        titulo={
          <Stack direction="row" spacing={1.5} component="span" sx={{ alignItems: 'center' }}>
            <span>Cartilla N.º {c.numero}</span>
            <EstadoChip estado={c.estado} />
          </Stack>
        }
        detalle={`${nombreCompleto(c.cliente)} · ${c.cliente.sector.ruta.nombre}, ${c.cliente.sector.nombre}`}
      >
        <Button startIcon={<Print />} onClick={() => window.print()}>
          Imprimir
        </Button>
        {abierto && (
          <Button variant="contained" startIcon={<Payments />} onClick={() => setCobrando(true)}>
            Registrar abono en oficina
          </Button>
        )}
      </Encabezado>

      <Paper sx={{ p: 3 }}>
        <Box sx={{ display: { xs: 'grid', sm: 'flex' }, gridTemplateColumns: '1fr 1fr', gap: { xs: 2.5, sm: 5 }, flexWrap: 'wrap', alignItems: 'flex-end' }}>
          <Cifra titulo="Saldo" valor={dinero(c.saldo)} fuerte />
          <Cifra titulo="Atrasado" valor={dinero(c.resumen.atrasado)} color={atrasado > 0 ? 'error.main' : undefined} />
          <Cifra titulo="Falta este mes" valor={dinero(c.resumen.faltaMesActual)} />
          <Cifra titulo="Por visita" valor={dinero(c.resumen.valorPorVisita)} />
          <Box sx={{ ml: { sm: 'auto' }, gridColumn: { xs: 'span 2', sm: 'auto' } }}>
            <TextField
              select
              label="Frecuencia de cobro"
              value={c.frecuencia}
              disabled={!abierto || frecuencia.isPending}
              onChange={(e) => frecuencia.mutate(e.target.value as Frecuencia)}
              sx={{ minWidth: 180 }}
            >
              {FRECUENCIAS.map((f) => (
                <MenuItem key={f.valor} value={f.valor}>
                  {f.texto}
                </MenuItem>
              ))}
            </TextField>
          </Box>
        </Box>
        <Box sx={{ borderTop: 1, borderColor: 'divider', mt: 3, pt: 2.5, display: 'grid', gap: 2.5, gridTemplateColumns: { xs: '1fr 1fr', md: 'repeat(4, 1fr)', lg: 'repeat(6, 1fr)' } }}>
          <Dato titulo="Cédula">{c.cliente.cedula}</Dato>
          <Dato titulo="Teléfono">{c.cliente.telefono ?? '—'}</Dato>
          <Box sx={{ gridColumn: { xs: 'span 2', lg: 'span 2' } }}>
            <Dato titulo="Dirección">
              {c.cliente.direccion}
              {c.cliente.referencia && (
                <Typography component="span" variant="body2" color="text.secondary">
                  {' '}
                  · {c.cliente.referencia}
                </Typography>
              )}
            </Dato>
          </Box>
          <Dato titulo="Fecha del crédito">{fecha(c.fechaCredito)}</Dato>
          <Dato titulo="Plan">
            {c.plazo} × {dinero(c.valorCuotaMensual)} · {pagadas} de {c.plazo} pagadas
          </Dato>
          <Dato titulo="Entrada">{dinero(c.entrada)}</Dato>
          <Dato titulo="Total del crédito">{dinero(c.montoTotal)}</Dato>
          <Dato titulo="Cobrador">{c.cobrador?.usuario.nombre ?? 'El de la ruta'}</Dato>
          {c.observacion && <Dato titulo="Observación">{c.observacion}</Dato>}
        </Box>
      </Paper>

      <Seccion>Artículos</Seccion>
      <Paper>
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

      <Stack direction={{ xs: 'column', lg: 'row' }} spacing={3}>
        <Box sx={{ flex: 1 }}>
          <Seccion>Cuotas</Seccion>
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
          <Seccion>Abonos</Seccion>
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
                {c.abonos.length === 0 && <FilaVacia columnas={6} texto="Este crédito todavía no tiene abonos." />}
              </TableBody>
            </Table>
          </Paper>
          {c.visitas.length > 0 && (
            <>
              <Seccion>Visitas</Seccion>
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
      {cobrando && <AbonoOficina credito={c} onCerrar={() => setCobrando(false)} onHecho={refrescar} />}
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

function AbonoOficina({ credito, onCerrar, onHecho }: { credito: TCartilla; onCerrar: () => void; onHecho: () => void }) {
  const aviso = useAviso()
  const saldo = Number(credito.saldo)
  const [monto, setMonto] = useState('')
  const [formaPago, setFormaPago] = useState<'EFECTIVO' | 'TRANSFERENCIA'>('EFECTIVO')
  const [observacion, setObservacion] = useState('')
  const valor = Number(monto.replace(',', '.'))
  const excede = valor > saldo
  // Montos de siempre, sin pasarse del saldo ni repetir valores.
  const vistos = new Set<number>()
  const rapidos = (
    [
      ['Por visita', Number(credito.resumen.valorPorVisita)],
      ['Falta del mes', Number(credito.resumen.faltaMesActual)],
      ['Para quedar al día', Number(credito.resumen.atrasado) + Number(credito.resumen.faltaMesActual)],
      ['Todo el saldo', saldo],
    ] as const
  )
    .map(([t, v]) => [t, Math.min(v, saldo)] as const)
    .filter(([, v]) => v > 0 && !vistos.has(v) && vistos.add(v))
  const registrar = useMutation({
    mutationFn: () =>
      api('/abonos', {
        cuerpo: {
          id: crypto.randomUUID(),
          creditoId: credito.id,
          monto: valor.toFixed(2),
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
      <DialogTitle>Abono en oficina · N.º {credito.numero}</DialogTitle>
      <DialogContent>
        <Typography variant="body2" color="text.secondary">
          {nombreCompleto(credito.cliente)} · saldo {dinero(saldo)}
        </Typography>
        <Stack spacing={2} sx={{ mt: 2 }}>
          <TextField
            label="Monto"
            value={monto}
            onChange={(e) => setMonto(e.target.value.replace(/[^\d.,]/g, ''))}
            autoFocus
            size="medium"
            error={excede}
            helperText={excede ? `Supera el saldo de ${dinero(saldo)}` : ' '}
            slotProps={{
              input: { startAdornment: <InputAdornment position="start">$</InputAdornment>, sx: { fontSize: '1.25rem', fontVariantNumeric: 'tabular-nums' } },
              htmlInput: { inputMode: 'decimal' },
            }}
            onKeyDown={(e) => e.key === 'Enter' && valor > 0 && !excede && registrar.mutate()}
          />
          <Stack direction="row" spacing={1} useFlexGap sx={{ flexWrap: 'wrap', mt: '-8px !important' }}>
            {rapidos.map(([t, v]) => (
              <Chip key={t} label={`${t} ${dinero(v)}`} onClick={() => setMonto(v.toFixed(2))} color={valor === v ? 'primary' : 'default'} variant={valor === v ? 'filled' : 'outlined'} />
            ))}
          </Stack>
          <ToggleButtonGroup exclusive fullWidth size="small" value={formaPago} onChange={(_, v) => v && setFormaPago(v)}>
            <ToggleButton value="EFECTIVO">Efectivo</ToggleButton>
            <ToggleButton value="TRANSFERENCIA">Transferencia</ToggleButton>
          </ToggleButtonGroup>
          <TextField label="Observación (opcional)" value={observacion} onChange={(e) => setObservacion(e.target.value)} />
        </Stack>
        <MensajeError error={registrar.error} />
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button variant="contained" disabled={!(valor > 0) || excede || registrar.isPending} onClick={() => registrar.mutate()}>
          {valor > 0 && !excede ? `Registrar ${dinero(valor)}` : 'Registrar'}
        </Button>
      </DialogActions>
    </Dialog>
  )
}
