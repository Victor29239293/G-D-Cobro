import { Add, AddCard, Edit, Search } from '@mui/icons-material'
import {
  Button,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  IconButton,
  InputAdornment,
  MenuItem,
  Paper,
  Stack,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TablePagination,
  TableRow,
  TextField,
  Tooltip,
  Typography,
} from '@mui/material'
import { keepPreviousData, useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { useState } from 'react'
import { Link } from 'react-router'
import { api, type Cliente, type Pagina, type Ruta } from '../api'
import { Cargando, Encabezado, FilaVacia, MensajeError, useAviso, useRetardado } from '../comun'
import { nombreCompleto } from '../formato'

export function Clientes() {
  const [q, setQ] = useState('')
  const [pagina, setPagina] = useState(0)
  const [editando, setEditando] = useState<Partial<Cliente> | null>(null)
  const qRetardado = useRetardado(q.trim())
  const params = new URLSearchParams({ pagina: String(pagina + 1), porPagina: '25', ...(qRetardado ? { q: qRetardado } : {}) })
  const { data, error, isFetching } = useQuery({
    queryKey: ['clientes', qRetardado, pagina],
    queryFn: () => api<Pagina<Cliente>>(`/clientes?${params}`),
    placeholderData: keepPreviousData,
  })

  return (
    <>
      <Encabezado titulo="Clientes" detalle={data ? `${data.total} ${data.total === 1 ? 'cliente' : 'clientes'}${q ? ' encontrados' : ''}` : ' '}>
        <Button variant="outlined" startIcon={<Add />} onClick={() => setEditando({})}>
          Nuevo cliente
        </Button>
      </Encabezado>
      <TextField
        placeholder="Buscar por cédula, nombres o apellidos"
        value={q}
        onChange={(e) => {
          setQ(e.target.value)
          setPagina(0)
        }}
        fullWidth
        autoFocus
        sx={{ mb: 2, bgcolor: 'background.paper' }}
        slotProps={{ input: { startAdornment: <InputAdornment position="start"><Search fontSize="small" /></InputAdornment> } }}
      />
      <MensajeError error={error} />
      <Paper sx={{ overflow: 'hidden' }}>
        <Cargando activo={isFetching} />
        <TableContainer>
          <Table size="small" sx={{ minWidth: 860 }}>
            <TableHead>
              <TableRow>
                <TableCell>Cliente</TableCell>
                <TableCell>Cédula</TableCell>
                <TableCell>Dirección</TableCell>
                <TableCell>Teléfono</TableCell>
                <TableCell>Ruta · sector</TableCell>
                <TableCell />
              </TableRow>
            </TableHead>
            <TableBody>
              {data?.datos.map((c) => (
                <TableRow key={c.id} hover>
                  <TableCell>
                    <Link to={`/creditos?clienteId=${c.id}`} title="Ver sus créditos">
                      {nombreCompleto(c)}
                    </Link>
                  </TableCell>
                  <TableCell>{c.cedula}</TableCell>
                  <TableCell>
                    {c.direccion}
                    {c.referencia && (
                      <Typography variant="caption" sx={{ display: 'block' }} color="text.secondary">
                        {c.referencia}
                      </Typography>
                    )}
                  </TableCell>
                  <TableCell sx={{ whiteSpace: 'nowrap' }}>{c.telefono ?? '—'}</TableCell>
                  <TableCell sx={{ whiteSpace: 'nowrap' }}>
                    {c.sector?.ruta.nombre} · {c.sector?.nombre}
                  </TableCell>
                  <TableCell align="right" sx={{ whiteSpace: 'nowrap' }}>
                    <Tooltip title="Nuevo crédito para este cliente">
                      <IconButton size="small" component={Link} to={`/creditos/nuevo?clienteId=${c.id}`} aria-label={`Nuevo crédito para ${nombreCompleto(c)}`}>
                        <AddCard fontSize="small" />
                      </IconButton>
                    </Tooltip>
                    <Tooltip title="Editar cliente">
                      <IconButton size="small" onClick={() => setEditando(c)} aria-label={`Editar ${nombreCompleto(c)}`}>
                        <Edit fontSize="small" />
                      </IconButton>
                    </Tooltip>
                  </TableCell>
                </TableRow>
              ))}
              {data?.datos.length === 0 && (
                <FilaVacia columnas={6} texto={q ? `Ningún cliente coincide con «${q}».` : 'Todavía no hay clientes.'}>
                  {q ? <Button onClick={() => setQ('')}>Limpiar búsqueda</Button> : <Button variant="outlined" onClick={() => setEditando({})}>Registrar el primer cliente</Button>}
                </FilaVacia>
              )}
            </TableBody>
          </Table>
        </TableContainer>
        <TablePagination
          component="div"
          count={data?.total ?? 0}
          page={pagina}
          rowsPerPage={25}
          rowsPerPageOptions={[25]}
          onPageChange={(_, p) => setPagina(p)}
          sx={{ borderTop: 1, borderColor: 'divider' }}
        />
      </Paper>
      {editando && <FormCliente inicial={editando} onCerrar={() => setEditando(null)} />}
    </>
  )
}

export function FormCliente({ inicial, onCerrar, onGuardado }: { inicial: Partial<Cliente>; onCerrar: () => void; onGuardado?: (c: Cliente) => void }) {
  const qc = useQueryClient()
  const aviso = useAviso()
  const [f, setF] = useState({
    cedula: inicial.cedula ?? '',
    nombres: inicial.nombres ?? '',
    apellidos: inicial.apellidos ?? '',
    telefono: inicial.telefono ?? '',
    direccion: inicial.direccion ?? '',
    referencia: inicial.referencia ?? '',
    sectorId: inicial.sectorId ?? '',
  })
  const rutas = useQuery({ queryKey: ['rutas'], queryFn: () => api<Ruta[]>('/rutas') })
  const guardar = useMutation({
    mutationFn: () => {
      const cuerpo = { ...f, telefono: f.telefono || undefined, referencia: f.referencia || undefined }
      return inicial.id
        ? api<Cliente>(`/clientes/${inicial.id}`, { metodo: 'PATCH', cuerpo })
        : api<Cliente>('/clientes', { cuerpo })
    },
    onSuccess: (c) => {
      qc.invalidateQueries({ queryKey: ['clientes'] })
      aviso('Cliente guardado')
      onGuardado?.(c)
      onCerrar()
    },
  })
  const campo = (k: keyof typeof f, etiqueta: string, extra: object = {}) => (
    <TextField label={etiqueta} value={f[k]} onChange={(e) => setF({ ...f, [k]: e.target.value })} fullWidth {...extra} />
  )

  return (
    <Dialog open onClose={onCerrar} maxWidth="sm" fullWidth>
      <DialogTitle>{inicial.id ? 'Editar cliente' : 'Nuevo cliente'}</DialogTitle>
      <DialogContent>
        <Stack spacing={2} sx={{ mt: 1 }}>
          {campo('cedula', 'Cédula', { required: true })}
          <Stack direction="row" spacing={2}>
            {campo('nombres', 'Nombres', { required: true })}
            {campo('apellidos', 'Apellidos', { required: true })}
          </Stack>
          {campo('telefono', 'Teléfono')}
          {campo('direccion', 'Dirección', { required: true })}
          {campo('referencia', 'Referencia (ej. frente a la tienda X)')}
          <TextField select label="Ruta y sector" value={f.sectorId} onChange={(e) => setF({ ...f, sectorId: e.target.value })} required>
            {rutas.data?.flatMap((r) =>
              r.sectores.map((s) => (
                <MenuItem key={s.id} value={s.id}>
                  {r.nombre} · {s.nombre}
                </MenuItem>
              )),
            )}
          </TextField>
        </Stack>
        <MensajeError error={guardar.error} />
      </DialogContent>
      <DialogActions>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button
          variant="contained"
          onClick={() => guardar.mutate()}
          disabled={guardar.isPending || !f.cedula || !f.nombres || !f.apellidos || !f.direccion || !f.sectorId}
        >
          Guardar
        </Button>
      </DialogActions>
    </Dialog>
  )
}
