import { Search } from '@mui/icons-material'
import {
  Alert,
  Button,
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
  Typography,
} from '@mui/material'
import { keepPreviousData, useQuery } from '@tanstack/react-query'
import { useState } from 'react'
import { Link, useNavigate, useSearchParams } from 'react-router'
import { api, type Credito, type Pagina, type Ruta } from '../api'
import { Cargando, Encabezado, EstadoChip, FilaVacia, MensajeError, useRetardado } from '../comun'
import { dinero, fecha, FRECUENCIAS, nombreCompleto } from '../formato'

export function Creditos() {
  const navegar = useNavigate()
  const [buscar] = useSearchParams()
  const clienteId = buscar.get('clienteId') ?? ''
  const [q, setQ] = useState('')
  const [estado, setEstado] = useState('')
  const [rutaId, setRutaId] = useState('')
  const [pagina, setPagina] = useState(0)
  const qRetardado = useRetardado(q.trim())
  const rutas = useQuery({ queryKey: ['rutas'], queryFn: () => api<Ruta[]>('/rutas') })
  const params = new URLSearchParams({ pagina: String(pagina + 1), porPagina: '25' })
  if (qRetardado) params.set('q', qRetardado)
  if (estado) params.set('estado', estado)
  if (rutaId) params.set('rutaId', rutaId)
  if (clienteId) params.set('clienteId', clienteId)
  const { data, error, isFetching } = useQuery({
    queryKey: ['creditos', params.toString()],
    queryFn: () => api<Pagina<Credito>>(`/creditos?${params}`),
    placeholderData: keepPreviousData,
  })
  const hayFiltros = !!(q || estado || rutaId)
  const limpiar = () => (setQ(''), setEstado(''), setRutaId(''), setPagina(0))

  return (
    <>
      <Encabezado titulo="Créditos" detalle={data ? `${data.total} ${data.total === 1 ? 'crédito' : 'créditos'}${hayFiltros ? ' con estos filtros' : ''}` : ' '} />
      <Stack direction={{ xs: 'column', md: 'row' }} spacing={1.5} sx={{ mb: 2 }}>
        <TextField
          placeholder="Buscar por número, cédula o nombre"
          value={q}
          onChange={(e) => (setQ(e.target.value), setPagina(0))}
          sx={{ flex: 1, bgcolor: 'background.paper' }}
          slotProps={{ input: { startAdornment: <InputAdornment position="start"><Search fontSize="small" /></InputAdornment> } }}
          autoFocus
        />
        <TextField select label="Estado" value={estado} onChange={(e) => (setEstado(e.target.value), setPagina(0))} sx={{ minWidth: 170, bgcolor: 'background.paper' }}>
          <MenuItem value="">Todos</MenuItem>
          <MenuItem value="VIGENTE">Vigente</MenuItem>
          <MenuItem value="EN_MORA">Atrasado</MenuItem>
          <MenuItem value="CANCELADO">Cancelado</MenuItem>
          <MenuItem value="ANULADO">Anulado</MenuItem>
        </TextField>
        <TextField select label="Ruta" value={rutaId} onChange={(e) => (setRutaId(e.target.value), setPagina(0))} sx={{ minWidth: 170, bgcolor: 'background.paper' }}>
          <MenuItem value="">Todas</MenuItem>
          {rutas.data?.map((r) => (
            <MenuItem key={r.id} value={r.id}>
              {r.nombre}
            </MenuItem>
          ))}
        </TextField>
        {hayFiltros && <Button onClick={limpiar}>Quitar filtros</Button>}
      </Stack>
      {clienteId && (
        <Alert severity="info" sx={{ mb: 2 }} action={<Button component={Link} to="/creditos" size="small">Ver todos</Button>}>
          Mostrando solo los créditos de un cliente.
        </Alert>
      )}
      <MensajeError error={error} />
      <Paper sx={{ overflow: 'hidden' }}>
        <Cargando activo={isFetching} />
        <TableContainer>
          <Table size="small" sx={{ minWidth: 820 }}>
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
                  <TableCell>
                    <Link to={`/creditos/${c.id}`} onClick={(e) => e.stopPropagation()}>
                      {c.numero}
                    </Link>
                  </TableCell>
                  <TableCell>
                    <Typography variant="body2" sx={{ fontWeight: 500 }}>
                      {nombreCompleto(c.cliente)}
                    </Typography>
                    <Typography variant="caption" color="text.secondary">
                      {c.cliente.cedula}
                    </Typography>
                  </TableCell>
                  <TableCell sx={{ whiteSpace: 'nowrap' }}>{fecha(c.fechaCredito)}</TableCell>
                  <TableCell sx={{ whiteSpace: 'nowrap' }}>
                    {c.plazo} × {dinero(c.valorCuotaMensual)}
                  </TableCell>
                  <TableCell>{FRECUENCIAS.find((f) => f.valor === c.frecuencia)?.texto}</TableCell>
                  <TableCell align="right" sx={{ fontWeight: 600, whiteSpace: 'nowrap' }}>
                    {dinero(c.saldo)}
                  </TableCell>
                  <TableCell>
                    <EstadoChip estado={c.estado} />
                  </TableCell>
                </TableRow>
              ))}
              {data?.datos.length === 0 && (
                <FilaVacia columnas={7} texto={hayFiltros ? 'Ningún crédito coincide con la búsqueda.' : 'Todavía no hay créditos.'}>
                  {hayFiltros ? (
                    <Button onClick={limpiar}>Quitar filtros</Button>
                  ) : (
                    <Button component={Link} to="/creditos/nuevo" variant="outlined">
                      Crear el primer crédito
                    </Button>
                  )}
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
    </>
  )
}
