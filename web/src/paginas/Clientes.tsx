import { Add, Edit } from '@mui/icons-material'
import {
  Button,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  IconButton,
  MenuItem,
  Paper,
  Stack,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TablePagination,
  TableRow,
  TextField,
  Typography,
} from '@mui/material'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { useState } from 'react'
import { Link } from 'react-router'
import { api, type Cliente, type Pagina, type Ruta } from '../api'
import { MensajeError, useAviso } from '../comun'
import { nombreCompleto } from '../formato'

export function Clientes() {
  const [q, setQ] = useState('')
  const [pagina, setPagina] = useState(0)
  const [editando, setEditando] = useState<Partial<Cliente> | null>(null)
  const params = new URLSearchParams({ pagina: String(pagina + 1), porPagina: '25', ...(q ? { q } : {}) })
  const { data, error } = useQuery({
    queryKey: ['clientes', q, pagina],
    queryFn: () => api<Pagina<Cliente>>(`/clientes?${params}`),
  })

  return (
    <>
      <Stack direction="row" sx={{ justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
        <Typography variant="h5">Clientes</Typography>
        <Button variant="contained" startIcon={<Add />} onClick={() => setEditando({})}>
          Nuevo cliente
        </Button>
      </Stack>
      <TextField
        label="Buscar por cédula, nombres o apellidos"
        value={q}
        onChange={(e) => {
          setQ(e.target.value)
          setPagina(0)
        }}
        fullWidth
        sx={{ mb: 2 }}
      />
      <MensajeError error={error} />
      <Paper>
        <Table size="small">
          <TableHead>
            <TableRow>
              <TableCell>Cédula</TableCell>
              <TableCell>Cliente</TableCell>
              <TableCell>Dirección</TableCell>
              <TableCell>Teléfono</TableCell>
              <TableCell>Ruta / sector</TableCell>
              <TableCell />
            </TableRow>
          </TableHead>
          <TableBody>
            {data?.datos.map((c) => (
              <TableRow key={c.id} hover>
                <TableCell>{c.cedula}</TableCell>
                <TableCell>
                  <Link to={`/creditos?clienteId=${c.id}`}>{nombreCompleto(c)}</Link>
                </TableCell>
                <TableCell>
                  {c.direccion}
                  {c.referencia && (
                    <Typography variant="caption" sx={{ display: 'block' }} color="text.secondary">
                      {c.referencia}
                    </Typography>
                  )}
                </TableCell>
                <TableCell>{c.telefono}</TableCell>
                <TableCell>
                  {c.sector?.ruta.nombre} · {c.sector?.nombre}
                </TableCell>
                <TableCell align="right" sx={{ whiteSpace: 'nowrap' }}>
                  <Button size="small" component={Link} to={`/creditos/nuevo?clienteId=${c.id}`}>
                    Nuevo crédito
                  </Button>
                  <IconButton size="small" onClick={() => setEditando(c)} aria-label="Editar">
                    <Edit fontSize="small" />
                  </IconButton>
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
        <TablePagination
          component="div"
          count={data?.total ?? 0}
          page={pagina}
          rowsPerPage={25}
          rowsPerPageOptions={[25]}
          onPageChange={(_, p) => setPagina(p)}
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
