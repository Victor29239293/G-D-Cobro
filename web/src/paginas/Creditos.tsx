import { Add } from '@mui/icons-material'
import {
  Button,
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
import { useQuery } from '@tanstack/react-query'
import { useState } from 'react'
import { Link, useNavigate, useSearchParams } from 'react-router'
import { api, type Credito, type Pagina, type Ruta } from '../api'
import { EstadoChip, MensajeError } from '../comun'
import { dinero, fecha, FRECUENCIAS, nombreCompleto } from '../formato'

export function Creditos() {
  const navegar = useNavigate()
  const [buscar] = useSearchParams()
  const clienteId = buscar.get('clienteId') ?? ''
  const [q, setQ] = useState('')
  const [estado, setEstado] = useState('')
  const [rutaId, setRutaId] = useState('')
  const [pagina, setPagina] = useState(0)
  const rutas = useQuery({ queryKey: ['rutas'], queryFn: () => api<Ruta[]>('/rutas') })
  const params = new URLSearchParams({ pagina: String(pagina + 1), porPagina: '25' })
  if (q) params.set('q', q)
  if (estado) params.set('estado', estado)
  if (rutaId) params.set('rutaId', rutaId)
  if (clienteId) params.set('clienteId', clienteId)
  const { data, error } = useQuery({
    queryKey: ['creditos', params.toString()],
    queryFn: () => api<Pagina<Credito>>(`/creditos?${params}`),
  })

  return (
    <>
      <Stack direction="row" sx={{ justifyContent: 'space-between', alignItems: 'center', mb: 2 }}>
        <Typography variant="h5">Créditos</Typography>
        <Button variant="contained" startIcon={<Add />} component={Link} to="/creditos/nuevo">
          Nuevo crédito
        </Button>
      </Stack>
      <Stack direction="row" spacing={2} sx={{ mb: 2 }}>
        <TextField label="Número, cédula o nombre" value={q} onChange={(e) => (setQ(e.target.value), setPagina(0))} sx={{ flex: 1 }} />
        <TextField select label="Estado" value={estado} onChange={(e) => (setEstado(e.target.value), setPagina(0))} sx={{ width: 180 }}>
          <MenuItem value="">Todos</MenuItem>
          <MenuItem value="VIGENTE">Vigente</MenuItem>
          <MenuItem value="EN_MORA">Atrasado</MenuItem>
          <MenuItem value="CANCELADO">Cancelado</MenuItem>
          <MenuItem value="ANULADO">Anulado</MenuItem>
        </TextField>
        <TextField select label="Ruta" value={rutaId} onChange={(e) => (setRutaId(e.target.value), setPagina(0))} sx={{ width: 180 }}>
          <MenuItem value="">Todas</MenuItem>
          {rutas.data?.map((r) => (
            <MenuItem key={r.id} value={r.id}>
              {r.nombre}
            </MenuItem>
          ))}
        </TextField>
      </Stack>
      {clienteId && (
        <Typography variant="body2" sx={{ mb: 1 }}>
          Mostrando los créditos de un cliente. <Link to="/creditos">Ver todos</Link>
        </Typography>
      )}
      <MensajeError error={error} />
      <Paper>
        <Table size="small">
          <TableHead>
            <TableRow>
              <TableCell>N.º</TableCell>
              <TableCell>Cliente</TableCell>
              <TableCell>Fecha</TableCell>
              <TableCell>Plan</TableCell>
              <TableCell>Frecuencia</TableCell>
              <TableCell align="right">Saldo</TableCell>
              <TableCell>Estado</TableCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {data?.datos.map((c) => (
              <TableRow key={c.id} hover sx={{ cursor: 'pointer' }} onClick={() => navegar(`/creditos/${c.id}`)}>
                <TableCell>{c.numero}</TableCell>
                <TableCell>
                  {nombreCompleto(c.cliente)}
                  <Typography variant="caption" sx={{ display: 'block' }} color="text.secondary">
                    {c.cliente.cedula}
                  </Typography>
                </TableCell>
                <TableCell>{fecha(c.fechaCredito)}</TableCell>
                <TableCell>
                  {c.plazo} × {dinero(c.valorCuotaMensual)}
                </TableCell>
                <TableCell>{FRECUENCIAS.find((f) => f.valor === c.frecuencia)?.texto}</TableCell>
                <TableCell align="right">{dinero(c.saldo)}</TableCell>
                <TableCell>
                  <EstadoChip estado={c.estado} />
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
    </>
  )
}
