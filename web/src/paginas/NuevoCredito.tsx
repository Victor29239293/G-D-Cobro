import { Add, Delete } from '@mui/icons-material'
import {
  Alert,
  Autocomplete,
  Button,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  IconButton,
  MenuItem,
  Paper,
  Stack,
  TextField,
  Typography,
} from '@mui/material'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { useEffect, useState } from 'react'
import { useNavigate, useSearchParams } from 'react-router'
import { api, type Articulo, type Cliente, type Credito, type Frecuencia, type Pagina } from '../api'
import { Encabezado, MensajeError, useAviso } from '../comun'
import { dinero, FRECUENCIAS, hoy, nombreCompleto } from '../formato'
import { FormCliente } from './Clientes'

interface Linea {
  articulo: Articulo | null
  serie: string
  precio: string
}

const centavos = (v: string) => Math.round(Number(v || 0) * 100)

export function NuevoCredito() {
  const navegar = useNavigate()
  const aviso = useAviso()
  const qc = useQueryClient()
  const [buscar] = useSearchParams()
  const [cliente, setCliente] = useState<Cliente | null>(null)
  const [textoCliente, setTextoCliente] = useState('')
  const [nuevoCliente, setNuevoCliente] = useState(false)
  const [nuevoArticulo, setNuevoArticulo] = useState<number | null>(null)
  const [f, setF] = useState({
    fechaCredito: hoy(),
    plazo: '12',
    valorCuotaMensual: '40.00',
    entrada: '0',
    frecuencia: 'SEMANAL' as Frecuencia,
    cobradorId: '',
    observacion: '',
  })
  const [lineas, setLineas] = useState<Linea[]>([{ articulo: null, serie: '', precio: '' }])

  const clientes = useQuery({
    queryKey: ['clientes', 'buscar', textoCliente],
    queryFn: () => api<Pagina<Cliente>>(`/clientes?porPagina=20&q=${encodeURIComponent(textoCliente)}`),
  })
  const clienteInicial = buscar.get('clienteId')
  useEffect(() => {
    if (clienteInicial) api<Cliente>(`/clientes/${clienteInicial}`).then(setCliente)
  }, [clienteInicial])
  const articulos = useQuery({ queryKey: ['articulos'], queryFn: () => api<Articulo[]>('/articulos') })
  const cobradores = useQuery({
    queryKey: ['cobradores'],
    queryFn: () => api<{ id: string; prefijoRecibo: string; usuario: { nombre: string }; ruta: { nombre: string } | null }[]>('/cobradores'),
  })

  const financiado = centavos(f.valorCuotaMensual) * Number(f.plazo || 0)
  const total = financiado + centavos(f.entrada)
  // Con un solo artículo, su precio es el total del crédito.
  const precioDe = (l: Linea) => (lineas.length === 1 ? (total / 100).toFixed(2) : l.precio)
  const sumaArticulos = lineas.reduce((s, l) => s + centavos(precioDe(l)), 0)
  const porVisita = { SEMANAL: 4, QUINCENAL: 2, MENSUAL: 1 }[f.frecuencia]

  const crear = useMutation({
    mutationFn: () =>
      api<Credito>('/creditos', {
        cuerpo: {
          clienteId: cliente!.id,
          fechaCredito: f.fechaCredito,
          plazo: Number(f.plazo),
          valorCuotaMensual: f.valorCuotaMensual,
          entrada: f.entrada || '0',
          frecuencia: f.frecuencia,
          cobradorId: f.cobradorId || undefined,
          observacion: f.observacion || undefined,
          detalles: lineas.map((l) => ({ articuloId: l.articulo!.id, serie: l.serie || undefined, precio: Number(precioDe(l)).toFixed(2) })),
        },
      }),
    onSuccess: (c) => {
      qc.invalidateQueries({ queryKey: ['creditos'] })
      aviso(`Crédito N.º ${c.numero} creado`)
      navegar(`/creditos/${c.id}`)
    },
  })

  const valido = cliente && lineas.every((l) => l.articulo) && sumaArticulos === total && financiado > 0

  return (
    <>
      <Encabezado titulo="Nuevo crédito" detalle="Las cuotas se generan solas: una por mes, con vencimiento a fin de mes." />
      <Paper sx={{ p: 3, maxWidth: 900 }}>
        <Stack spacing={2}>
          <Stack direction="row" spacing={1} sx={{ alignItems: 'center' }}>
            <Autocomplete
              sx={{ flex: 1 }}
              options={clientes.data?.datos ?? []}
              value={cliente}
              onChange={(_, v) => setCliente(v)}
              onInputChange={(_, v) => setTextoCliente(v)}
              getOptionLabel={(c) => `${nombreCompleto(c)} · ${c.cedula}`}
              isOptionEqualToValue={(a, b) => a.id === b.id}
              filterOptions={(x) => x}
              renderInput={(p) => <TextField {...p} label="Cliente (buscar por cédula o nombre)" />}
            />
            <Button onClick={() => setNuevoCliente(true)}>Nuevo cliente</Button>
          </Stack>

          <Stack direction="row" spacing={2}>
            <TextField
              type="date"
              label="Fecha del crédito"
              value={f.fechaCredito}
              onChange={(e) => setF({ ...f, fechaCredito: e.target.value })}
              slotProps={{ inputLabel: { shrink: true } }}
            />
            <TextField type="number" label="Plazo (meses)" value={f.plazo} onChange={(e) => setF({ ...f, plazo: e.target.value })} />
            <TextField
              type="number"
              label="Cuota mensual ($)"
              value={f.valorCuotaMensual}
              onChange={(e) => setF({ ...f, valorCuotaMensual: e.target.value })}
            />
            <TextField type="number" label="Entrada ($)" value={f.entrada} onChange={(e) => setF({ ...f, entrada: e.target.value })} />
          </Stack>

          <Stack direction="row" spacing={2}>
            <TextField
              select
              label="Frecuencia de cobro"
              value={f.frecuencia}
              onChange={(e) => setF({ ...f, frecuencia: e.target.value as Frecuencia })}
              sx={{ width: 220 }}
            >
              {FRECUENCIAS.map((fr) => (
                <MenuItem key={fr.valor} value={fr.valor}>
                  {fr.texto}
                </MenuItem>
              ))}
            </TextField>
            <TextField
              select
              label="Cobrador (opcional)"
              value={f.cobradorId}
              onChange={(e) => setF({ ...f, cobradorId: e.target.value })}
              sx={{ width: 280 }}
            >
              <MenuItem value="">El de la ruta del cliente</MenuItem>
              {cobradores.data?.map((c) => (
                <MenuItem key={c.id} value={c.id}>
                  {c.usuario.nombre} ({c.ruta?.nombre ?? 'sin ruta'})
                </MenuItem>
              ))}
            </TextField>
          </Stack>

          <Alert severity="info">
            Total a crédito: <b>{dinero(total / 100)}</b> ({f.plazo} × {dinero(f.valorCuotaMensual)}
            {centavos(f.entrada) > 0 && ` + entrada ${dinero(f.entrada)}`}). El cobrador pedirá{' '}
            <b>{dinero(Math.ceil(centavos(f.valorCuotaMensual) / porVisita) / 100)}</b> por visita.
          </Alert>

          <Typography variant="subtitle1">Artículos</Typography>
          {lineas.map((l, i) => (
            <Stack key={i} direction="row" spacing={1} sx={{ alignItems: 'center' }}>
              <Autocomplete
                sx={{ flex: 2 }}
                options={articulos.data ?? []}
                value={l.articulo}
                onChange={(_, v) => setLineas(lineas.map((x, j) => (j === i ? { ...x, articulo: v } : x)))}
                getOptionLabel={(a) => [a.descripcion, a.marca, a.modelo].filter(Boolean).join(' · ')}
                isOptionEqualToValue={(a, b) => a.id === b.id}
                renderInput={(p) => <TextField {...p} label="Artículo" />}
              />
              <Button size="small" onClick={() => setNuevoArticulo(i)}>
                Nuevo
              </Button>
              <TextField
                label="Serie"
                value={l.serie}
                onChange={(e) => setLineas(lineas.map((x, j) => (j === i ? { ...x, serie: e.target.value } : x)))}
                sx={{ flex: 1 }}
              />
              <TextField
                type="number"
                label="Precio ($)"
                value={precioDe(l)}
                disabled={lineas.length === 1}
                onChange={(e) => setLineas(lineas.map((x, j) => (j === i ? { ...x, precio: e.target.value } : x)))}
                sx={{ width: 130 }}
              />
              <IconButton disabled={lineas.length === 1} onClick={() => setLineas(lineas.filter((_, j) => j !== i))} aria-label="Quitar">
                <Delete />
              </IconButton>
            </Stack>
          ))}
          <Button startIcon={<Add />} onClick={() => setLineas([...lineas, { articulo: null, serie: '', precio: '' }])} sx={{ alignSelf: 'start' }}>
            Agregar otro artículo
          </Button>
          {sumaArticulos !== total && (
            <Alert severity="warning">
              Los precios de los artículos suman {dinero(sumaArticulos / 100)}; deben sumar {dinero(total / 100)}.
            </Alert>
          )}
          <TextField label="Observación" value={f.observacion} onChange={(e) => setF({ ...f, observacion: e.target.value })} />
          <MensajeError error={crear.error} />
          <Button variant="contained" size="large" disabled={!valido || crear.isPending} onClick={() => crear.mutate()}>
            Crear crédito y generar cuotas
          </Button>
        </Stack>
      </Paper>
      {nuevoCliente && <FormCliente inicial={{}} onCerrar={() => setNuevoCliente(false)} onGuardado={setCliente} />}
      {nuevoArticulo !== null && (
        <FormArticulo
          onCerrar={() => setNuevoArticulo(null)}
          onGuardado={(a) => {
            qc.invalidateQueries({ queryKey: ['articulos'] })
            setLineas(lineas.map((x, j) => (j === nuevoArticulo ? { ...x, articulo: a } : x)))
          }}
        />
      )}
    </>
  )
}

function FormArticulo({ onCerrar, onGuardado }: { onCerrar: () => void; onGuardado: (a: Articulo) => void }) {
  const [f, setF] = useState({ descripcion: '', marca: '', modelo: '' })
  const guardar = useMutation({
    mutationFn: () => api<Articulo>('/articulos', { cuerpo: { descripcion: f.descripcion, marca: f.marca || undefined, modelo: f.modelo || undefined } }),
    onSuccess: (a) => {
      onGuardado(a)
      onCerrar()
    },
  })
  return (
    <Dialog open onClose={onCerrar} maxWidth="xs" fullWidth>
      <DialogTitle>Nuevo artículo</DialogTitle>
      <DialogContent>
        <Stack spacing={2} sx={{ mt: 1 }}>
          <TextField label="Descripción (ej. Refrigeradora)" value={f.descripcion} onChange={(e) => setF({ ...f, descripcion: e.target.value })} />
          <TextField label="Marca" value={f.marca} onChange={(e) => setF({ ...f, marca: e.target.value })} />
          <TextField label="Modelo" value={f.modelo} onChange={(e) => setF({ ...f, modelo: e.target.value })} />
        </Stack>
        <MensajeError error={guardar.error} />
      </DialogContent>
      <DialogActions>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button variant="contained" disabled={!f.descripcion || guardar.isPending} onClick={() => guardar.mutate()}>
          Guardar
        </Button>
      </DialogActions>
    </Dialog>
  )
}
