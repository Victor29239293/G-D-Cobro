import { AddAPhoto, Close, Delete, RotateRight, Save, ZoomIn, ZoomOut } from '@mui/icons-material'
import {
  Alert,
  Autocomplete,
  Box,
  Button,
  Chip,
  IconButton,
  MenuItem,
  Paper,
  Stack,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableRow,
  TextField,
  Tooltip,
  Typography,
} from '@mui/material'
import { useMutation, useQuery } from '@tanstack/react-query'
import { useEffect, useRef, useState, type KeyboardEvent } from 'react'
import { Link } from 'react-router'
import { api, type Cliente, type Frecuencia, type Pagina, type Ruta } from '../api'
import { Encabezado, MensajeError, useAviso } from '../comun'
import { dinero, FRECUENCIAS } from '../formato'

interface Pago {
  fecha: string
  monto: string
  recibo: string
  formaPago: 'EFECTIVO' | 'TRANSFERENCIA'
}

const VACIO = {
  cedula: '',
  nombres: '',
  apellidos: '',
  telefono: '',
  direccion: '',
  referencia: '',
  numeroCredito: '',
  fechaCredito: '',
  articulo: '',
  marca: '',
  modelo: '',
  serie: '',
  plazo: '12',
  cuotaMensual: '',
  entrada: '',
}

const centavos = (v: string) => Math.round(Number(v || 0) * 100)
const PAGO_VACIO: Pago = {
  fecha: '',
  monto: '',
  recibo: '',
  formaPago: 'EFECTIVO',
}

/** Fecha siguiente según cada cuánto pasa el cobrador. */
function siguienteFecha(fecha: string, frecuencia: Frecuencia) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(fecha)) return ''
  const d = new Date(`${fecha}T12:00:00Z`)
  if (frecuencia === 'MENSUAL') d.setUTCMonth(d.getUTCMonth() + 1)
  else d.setUTCDate(d.getUTCDate() + (frecuencia === 'SEMANAL' ? 7 : 15))
  return d.toISOString().slice(0, 10)
}

/**
 * Digitar una cartilla de papel mirando su foto. La foto se muestra solo en este
 * navegador (URL local); nunca se envía al servidor ni se guarda.
 */
export function DigitarCartilla() {
  const aviso = useAviso()
  const [f, setF] = useState(VACIO)
  const [ruta, setRuta] = useState('')
  const [sector, setSector] = useState('')
  const [frecuencia, setFrecuencia] = useState<Frecuencia>('SEMANAL')
  const [pagos, setPagos] = useState<Pago[]>([{ ...PAGO_VACIO }])
  const [existente, setExistente] = useState<Cliente | null>(null)
  const [guardados, setGuardados] = useState<{ id: string; numero: number }[]>([])
  const tabla = useRef<HTMLTableSectionElement>(null)
  const primerCampo = useRef<HTMLInputElement>(null)

  const rutas = useQuery({
    queryKey: ['rutas'],
    queryFn: () => api<Ruta[]>('/rutas'),
  })
  const sectores = rutas.data?.find((r) => r.nombre === ruta)?.sectores.map((s) => s.nombre) ?? []

  const cambiar = (campo: keyof typeof VACIO) => (e: { target: { value: string } }) => setF({ ...f, [campo]: e.target.value })

  // Si la cédula ya es de un cliente, el servidor usa ese cliente: se muestran sus datos.
  const buscarCliente = async () => {
    const cedula = f.cedula.trim()
    setExistente(null)
    if (cedula.length < 10) return
    const r = await api<Pagina<Cliente>>(`/clientes?porPagina=5&q=${encodeURIComponent(cedula)}`).catch(() => null)
    const c = r?.datos.find((x) => x.cedula === cedula)
    if (!c) return
    setExistente(c)
    setF((v) => ({
      ...v,
      nombres: c.nombres,
      apellidos: c.apellidos,
      telefono: c.telefono ?? '',
      direccion: c.direccion,
      referencia: c.referencia ?? '',
    }))
    if (c.sector) {
      setRuta(c.sector.ruta.nombre)
      setSector(c.sector.nombre)
    }
  }

  const financiado = centavos(f.cuotaMensual) * Number(f.plazo || 0)
  const validos = pagos.filter((p) => p.fecha && centavos(p.monto) > 0)
  const pagado = validos.reduce((s, p) => s + centavos(p.monto), 0)
  const saldo = financiado - pagado

  const cambiarPago = (i: number, cambios: Partial<Pago>) => setPagos(pagos.map((p, j) => (j === i ? { ...p, ...cambios } : p)))
  const enfocarPago = (i: number) =>
    setTimeout(() => tabla.current?.querySelector<HTMLInputElement>(`[data-pago="${i}"] input`)?.focus(), 0)

  // Enter en la última fila agrega otra con la fecha siguiente y el mismo monto.
  const alPresionar = (i: number) => (e: KeyboardEvent) => {
    if (e.key !== 'Enter') return
    e.preventDefault()
    if (i < pagos.length - 1) return enfocarPago(i + 1)
    const ultimo = pagos[i]
    setPagos([
      ...pagos,
      {
        ...PAGO_VACIO,
        fecha: siguienteFecha(ultimo.fecha || f.fechaCredito, frecuencia),
        monto: ultimo.monto,
        formaPago: ultimo.formaPago,
      },
    ])
    enfocarPago(i + 1)
  }

  const guardar = useMutation({
    mutationFn: () =>
      api<{ id: string; numero: number; saldo: string; estado: string }>('/importacion/cartilla', {
        cuerpo: {
          cedula: f.cedula.trim(),
          nombres: f.nombres.trim(),
          apellidos: f.apellidos.trim(),
          telefono: f.telefono.trim() || undefined,
          direccion: f.direccion.trim(),
          referencia: f.referencia.trim() || undefined,
          ruta,
          sector: sector.trim(),
          numeroCredito: f.numeroCredito ? Number(f.numeroCredito) : undefined,
          fechaCredito: f.fechaCredito,
          articulo: f.articulo.trim(),
          marca: f.marca.trim() || undefined,
          modelo: f.modelo.trim() || undefined,
          serie: f.serie.trim() || undefined,
          plazo: Number(f.plazo),
          cuotaMensual: (centavos(f.cuotaMensual) / 100).toFixed(2),
          entrada: f.entrada ? (centavos(f.entrada) / 100).toFixed(2) : undefined,
          frecuencia,
          pagos: validos.map((p) => ({
            fecha: p.fecha,
            monto: (centavos(p.monto) / 100).toFixed(2),
            recibo: p.recibo.trim() || undefined,
            formaPago: p.formaPago,
          })),
        },
      }),
    onSuccess: (r) => {
      aviso(`Cartilla N.º ${r.numero} guardada · saldo ${dinero(r.saldo)}`)
      setGuardados((g) => [{ id: r.id, numero: r.numero }, ...g])
      // Se conservan ruta, sector, frecuencia y plan, que suelen repetirse entre cartillas seguidas.
      setF({ ...VACIO, plazo: f.plazo, cuotaMensual: f.cuotaMensual })
      setPagos([{ ...PAGO_VACIO }])
      setExistente(null)
      window.scrollTo({ top: 0 })
      primerCampo.current?.focus()
    },
  })

  const faltan = [
    !f.cedula.trim() && 'cédula',
    !existente && !f.nombres.trim() && 'nombres',
    !existente && !f.apellidos.trim() && 'apellidos',
    !existente && !f.direccion.trim() && 'dirección',
    !ruta && 'ruta',
    !sector.trim() && 'sector',
    !f.fechaCredito && 'fecha del crédito',
    !f.articulo.trim() && 'artículo',
    !(Number(f.plazo) > 0) && 'plazo',
    !(centavos(f.cuotaMensual) > 0) && 'cuota',
  ].filter(Boolean)

  return (
    <>
      <Encabezado
        titulo="Digitar cartilla"
        detalle="Copie la cartilla de papel con sus pagos. Al guardar queda el crédito con todo su historial y el formulario listo para la siguiente."
      >
        {guardados.length > 0 && <Chip color="success" label={`${guardados.length} guardadas en esta sesión`} />}
      </Encabezado>

      <Box
        sx={{
          display: 'grid',
          gap: 2,
          gridTemplateColumns: {
            xs: '1fr',
            lg: 'minmax(0, 5fr) minmax(0, 7fr)',
          },
          alignItems: 'start',
        }}
      >
        <VisorFoto />

        <Stack spacing={2}>
          <Paper sx={{ p: 2.5 }}>
            <Typography variant="subtitle2" gutterBottom>
              Cliente
            </Typography>
            <Box
              sx={{
                display: 'grid',
                gap: 1.5,
                gridTemplateColumns: { xs: '1fr', sm: '1fr 1fr' },
              }}
            >
              <TextField
                label="Cédula"
                value={f.cedula}
                onChange={cambiar('cedula')}
                onBlur={buscarCliente}
                inputRef={primerCampo}
                autoFocus
                helperText={existente ? 'Cliente ya registrado: se usan sus datos' : ' '}
              />
              <TextField label="Teléfono" value={f.telefono} onChange={cambiar('telefono')} disabled={!!existente} helperText=" " />
              <TextField label="Nombres" value={f.nombres} onChange={cambiar('nombres')} disabled={!!existente} />
              <TextField label="Apellidos" value={f.apellidos} onChange={cambiar('apellidos')} disabled={!!existente} />
              <TextField label="Dirección" value={f.direccion} onChange={cambiar('direccion')} disabled={!!existente} />
              <TextField label="Referencia" value={f.referencia} onChange={cambiar('referencia')} disabled={!!existente} />
              <TextField select label="Ruta" value={ruta} onChange={(e) => (setRuta(e.target.value), setSector(''))}>
                {rutas.data?.map((r) => (
                  <MenuItem key={r.id} value={r.nombre}>
                    {r.nombre}
                  </MenuItem>
                ))}
              </TextField>
              <Autocomplete
                freeSolo
                options={sectores}
                inputValue={sector}
                onInputChange={(_, v) => setSector(v)}
                disabled={!ruta}
                renderInput={(p) => <TextField {...p} label="Sector" helperText={ruta ? 'Si no existe, se crea' : 'Elija la ruta'} />}
              />
            </Box>
          </Paper>

          <Paper sx={{ p: 2.5 }}>
            <Typography variant="subtitle2" gutterBottom>
              Crédito
            </Typography>
            <Box
              sx={{
                display: 'grid',
                gap: 1.5,
                gridTemplateColumns: { xs: '1fr 1fr', sm: 'repeat(4, 1fr)' },
              }}
            >
              <TextField
                label="N.º cartilla"
                value={f.numeroCredito}
                onChange={cambiar('numeroCredito')}
                slotProps={{ htmlInput: { inputMode: 'numeric' } }}
              />
              <TextField
                type="date"
                label="Fecha crédito"
                value={f.fechaCredito}
                onChange={cambiar('fechaCredito')}
                slotProps={{ inputLabel: { shrink: true } }}
              />
              <TextField label="Artículo" value={f.articulo} onChange={cambiar('articulo')} sx={{ gridColumn: { sm: 'span 2' } }} />
              <TextField label="Marca" value={f.marca} onChange={cambiar('marca')} />
              <TextField label="Modelo" value={f.modelo} onChange={cambiar('modelo')} />
              <TextField label="Serie" value={f.serie} onChange={cambiar('serie')} sx={{ gridColumn: { sm: 'span 2' } }} />
              <TextField
                label="Plazo (meses)"
                value={f.plazo}
                onChange={cambiar('plazo')}
                slotProps={{ htmlInput: { inputMode: 'numeric' } }}
              />
              <TextField
                label="Cuota mensual"
                value={f.cuotaMensual}
                onChange={cambiar('cuotaMensual')}
                slotProps={{ htmlInput: { inputMode: 'decimal' } }}
              />
              <TextField
                label="Entrada"
                value={f.entrada}
                onChange={cambiar('entrada')}
                slotProps={{ htmlInput: { inputMode: 'decimal' } }}
              />
              <TextField select label="Frecuencia" value={frecuencia} onChange={(e) => setFrecuencia(e.target.value as Frecuencia)}>
                {FRECUENCIAS.map((x) => (
                  <MenuItem key={x.valor} value={x.valor}>
                    {x.texto}
                  </MenuItem>
                ))}
              </TextField>
            </Box>
          </Paper>

          <Paper sx={{ p: 2.5 }}>
            <Stack
              direction="row"
              sx={{
                alignItems: 'baseline',
                justifyContent: 'space-between',
                flexWrap: 'wrap',
                gap: 1,
              }}
            >
              <Typography variant="subtitle2">Pagos de la cartilla</Typography>
              <Typography variant="body2" color="text.secondary">
                Enter en la última fila agrega otra con la fecha siguiente y el mismo monto.
              </Typography>
            </Stack>
            <Box sx={{ overflowX: 'auto', my: 1 }}>
              <Table size="small" sx={{ '& th, & td': { px: 1 } }}>
                <TableHead>
                  <TableRow>
                    <TableCell sx={{ width: 32 }}>#</TableCell>
                    <TableCell>Fecha</TableCell>
                    <TableCell>Monto</TableCell>
                    <TableCell>Recibo</TableCell>
                    <TableCell>Forma</TableCell>
                    <TableCell sx={{ width: 40 }} />
                  </TableRow>
                </TableHead>
                <TableBody ref={tabla}>
                  {pagos.map((p, i) => (
                    <TableRow key={i} data-pago={i}>
                      <TableCell>{i + 1}</TableCell>
                      <TableCell>
                        <TextField
                          type="date"
                          size="small"
                          variant="standard"
                          value={p.fecha}
                          onChange={(e) => cambiarPago(i, { fecha: e.target.value })}
                          onKeyDown={alPresionar(i)}
                          slotProps={{
                            htmlInput: {
                              'aria-label': `Fecha del pago ${i + 1}`,
                            },
                          }}
                        />
                      </TableCell>
                      <TableCell>
                        <TextField
                          size="small"
                          variant="standard"
                          value={p.monto}
                          onChange={(e) => cambiarPago(i, { monto: e.target.value })}
                          onKeyDown={alPresionar(i)}
                          slotProps={{
                            htmlInput: {
                              inputMode: 'decimal',
                              'aria-label': `Monto del pago ${i + 1}`,
                            },
                          }}
                          sx={{ width: 90 }}
                        />
                      </TableCell>
                      <TableCell>
                        <TextField
                          size="small"
                          variant="standard"
                          value={p.recibo}
                          onChange={(e) => cambiarPago(i, { recibo: e.target.value })}
                          onKeyDown={alPresionar(i)}
                          slotProps={{
                            htmlInput: {
                              'aria-label': `Recibo del pago ${i + 1}`,
                            },
                          }}
                          sx={{ width: 90 }}
                        />
                      </TableCell>
                      <TableCell>
                        <TextField
                          select
                          size="small"
                          variant="standard"
                          value={p.formaPago}
                          onChange={(e) =>
                            cambiarPago(i, {
                              formaPago: e.target.value as Pago['formaPago'],
                            })
                          }
                          slotProps={{
                            htmlInput: {
                              'aria-label': `Forma del pago ${i + 1}`,
                            },
                          }}
                        >
                          <MenuItem value="EFECTIVO">Efectivo</MenuItem>
                          <MenuItem value="TRANSFERENCIA">Transferencia</MenuItem>
                        </TextField>
                      </TableCell>
                      <TableCell>
                        <IconButton
                          size="small"
                          aria-label={`Quitar pago ${i + 1}`}
                          onClick={() => setPagos(pagos.length > 1 ? pagos.filter((_, j) => j !== i) : [{ ...PAGO_VACIO }])}
                        >
                          <Delete fontSize="small" />
                        </IconButton>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </Box>
            <Stack
              direction="row"
              spacing={3}
              sx={{
                flexWrap: 'wrap',
                rowGap: 1,
                mt: 2,
                fontVariantNumeric: 'tabular-nums',
              }}
            >
              <Typography>
                Financiado: <b>{dinero(financiado / 100)}</b>
              </Typography>
              <Typography>
                Pagado ({validos.length}): <b>{dinero(pagado / 100)}</b>
              </Typography>
              <Typography color={saldo < 0 ? 'error' : undefined}>
                Saldo: <b>{dinero(saldo / 100)}</b>
              </Typography>
            </Stack>
            {saldo < 0 && (
              <Alert severity="error" sx={{ mt: 1 }}>
                Los pagos suman más que plazo × cuota. Revise los montos o el plan.
              </Alert>
            )}
          </Paper>

          <MensajeError error={guardar.error} />
          <Stack direction="row" spacing={2} sx={{ alignItems: 'center', flexWrap: 'wrap', rowGap: 1 }}>
            <Button
              variant="contained"
              size="large"
              startIcon={<Save />}
              disabled={guardar.isPending || faltan.length > 0 || saldo < 0}
              onClick={() => guardar.mutate()}
            >
              Guardar y siguiente
            </Button>
            {faltan.length > 0 && (
              <Typography variant="body2" color="text.secondary">
                Falta: {faltan.join(', ')}
              </Typography>
            )}
          </Stack>
          {guardados.length > 0 && (
            <Typography variant="body2" color="text.secondary">
              Guardadas:{' '}
              {guardados.slice(0, 10).map((g, i) => (
                <span key={g.id}>
                  {i > 0 && ', '}
                  <Link to={`/creditos/${g.id}`}>N.º {g.numero}</Link>
                </span>
              ))}
            </Typography>
          )}
        </Stack>
      </Box>
    </>
  )
}

/** Foto de la cartilla para copiarla. Vive solo en la memoria del navegador. */
function VisorFoto() {
  const [url, setUrl] = useState<string | null>(null)
  const [zoom, setZoom] = useState(1)
  const [giro, setGiro] = useState(0)
  useEffect(() => () => void (url && URL.revokeObjectURL(url)), [url])

  const elegir = (archivo?: File) => {
    if (!archivo) return
    setUrl(URL.createObjectURL(archivo))
    setZoom(1)
    setGiro(0)
  }

  return (
    <Paper sx={{ p: 2, position: { lg: 'sticky' }, top: { lg: 16 } }}>
      <Stack direction="row" sx={{ alignItems: 'center', gap: 1, mb: url ? 1 : 0, flexWrap: 'wrap' }}>
        <Button variant="outlined" component="label" startIcon={<AddAPhoto />}>
          {url ? 'Otra foto' : 'Foto de la cartilla'}
          <input
            hidden
            type="file"
            accept="image/*"
            capture="environment"
            onChange={(e) => (elegir(e.target.files?.[0]), (e.target.value = ''))}
          />
        </Button>
        {url && (
          <>
            <Tooltip title="Alejar">
              <IconButton onClick={() => setZoom((z) => Math.max(0.5, z - 0.25))} aria-label="Alejar">
                <ZoomOut />
              </IconButton>
            </Tooltip>
            <Tooltip title="Acercar">
              <IconButton onClick={() => setZoom((z) => Math.min(4, z + 0.25))} aria-label="Acercar">
                <ZoomIn />
              </IconButton>
            </Tooltip>
            <Tooltip title="Girar">
              <IconButton onClick={() => setGiro((g) => (g + 90) % 360)} aria-label="Girar">
                <RotateRight />
              </IconButton>
            </Tooltip>
            <Tooltip title="Quitar foto">
              <IconButton onClick={() => setUrl(null)} aria-label="Quitar foto">
                <Close />
              </IconButton>
            </Tooltip>
          </>
        )}
      </Stack>
      {url ? (
        <Box
          sx={{
            overflow: 'auto',
            maxHeight: { xs: 360, lg: 'calc(100vh - 140px)' },
            bgcolor: 'grey.100',
            borderRadius: 1,
          }}
        >
          <Box
            component="img"
            src={url}
            alt="Cartilla que se está digitando"
            sx={{
              display: 'block',
              width: `${zoom * 100}%`,
              transform: `rotate(${giro}deg)`,
              transformOrigin: 'center',
              transition: 'transform .2s',
            }}
          />
        </Box>
      ) : (
        <Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>
          Opcional: tome o elija la foto para copiarla mientras digita. Se ve solo en este equipo; no se envía ni se guarda.
        </Typography>
      )}
    </Paper>
  )
}
