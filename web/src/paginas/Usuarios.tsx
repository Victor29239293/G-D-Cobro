import { Add, Edit } from '@mui/icons-material'
import {
  Button,
  Chip,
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
  TableRow,
  TextField,
  Typography,
} from '@mui/material'
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { useState } from 'react'
import { api, type Rol, type Ruta, type Usuario } from '../api'
import { Encabezado, MensajeError, useAviso } from '../comun'

const ROLES: Record<Rol, string> = { ADMINISTRADOR: 'Administrador', SECRETARIA: 'Secretaría', COBRADOR: 'Cobrador' }

export function Usuarios() {
  const { data, error } = useQuery({ queryKey: ['usuarios'], queryFn: () => api<Usuario[]>('/usuarios') })
  const [editando, setEditando] = useState<Partial<Usuario> | null>(null)
  return (
    <>
      <Encabezado titulo="Usuarios" detalle="Secretaría y administración entran a esta web; los cobradores, a la app del teléfono.">
        <Button variant="outlined" startIcon={<Add />} onClick={() => setEditando({})}>
          Nuevo usuario
        </Button>
      </Encabezado>
      <MensajeError error={error} />
      <Paper>
        <Table size="small">
          <TableHead>
            <TableRow>
              <TableCell>Nombre</TableCell>
              <TableCell>Usuario</TableCell>
              <TableCell>Rol</TableCell>
              <TableCell>Ruta</TableCell>
              <TableCell>Prefijo recibo</TableCell>
              <TableCell>Estado</TableCell>
              <TableCell />
            </TableRow>
          </TableHead>
          <TableBody>
            {data?.map((u) => (
              <TableRow key={u.id}>
                <TableCell>{u.nombre}</TableCell>
                <TableCell>{u.usuario}</TableCell>
                <TableCell>{ROLES[u.rol]}</TableCell>
                <TableCell>{u.cobrador?.ruta?.nombre ?? ''}</TableCell>
                <TableCell>{u.cobrador?.prefijoRecibo ?? ''}</TableCell>
                <TableCell>
                  {u.estado === 'ACTIVO' ? (
                    <Typography variant="body2" color="text.secondary" component="span">
                      Activo
                    </Typography>
                  ) : (
                    <Chip size="small" label="Inactivo" />
                  )}
                </TableCell>
                <TableCell align="right">
                  <IconButton size="small" onClick={() => setEditando(u)} aria-label={`Editar ${u.nombre}`}>
                    <Edit fontSize="small" />
                  </IconButton>
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </Paper>
      {editando && <FormUsuario inicial={editando} onCerrar={() => setEditando(null)} />}
    </>
  )
}

function FormUsuario({ inicial, onCerrar }: { inicial: Partial<Usuario>; onCerrar: () => void }) {
  const qc = useQueryClient()
  const aviso = useAviso()
  const rutas = useQuery({ queryKey: ['rutas'], queryFn: () => api<Ruta[]>('/rutas') })
  const nuevo = !inicial.id
  const [f, setF] = useState({
    nombre: inicial.nombre ?? '',
    usuario: inicial.usuario ?? '',
    clave: '',
    rol: (inicial.rol ?? 'COBRADOR') as Rol,
    estado: inicial.estado ?? 'ACTIVO',
    cedula: inicial.cobrador?.cedula ?? '',
    telefono: inicial.cobrador?.telefono ?? '',
    prefijoRecibo: inicial.cobrador?.prefijoRecibo ?? '',
    rutaId: inicial.cobrador?.rutaId ?? '',
  })
  const guardar = useMutation({
    mutationFn: () =>
      nuevo
        ? api('/usuarios', {
            cuerpo: {
              nombre: f.nombre,
              usuario: f.usuario,
              clave: f.clave,
              rol: f.rol,
              cobrador:
                f.rol === 'COBRADOR'
                  ? { cedula: f.cedula, telefono: f.telefono || undefined, prefijoRecibo: f.prefijoRecibo.toUpperCase(), rutaId: f.rutaId || undefined }
                  : undefined,
            },
          })
        : api(`/usuarios/${inicial.id}`, {
            metodo: 'PATCH',
            cuerpo: {
              nombre: f.nombre,
              estado: f.estado,
              clave: f.clave || undefined,
              ...(inicial.cobrador ? { rutaId: f.rutaId || undefined, telefono: f.telefono || undefined } : {}),
            },
          }),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['usuarios'] })
      qc.invalidateQueries({ queryKey: ['rutas'] })
      aviso('Usuario guardado')
      onCerrar()
    },
  })
  const esCobrador = f.rol === 'COBRADOR'
  return (
    <Dialog open onClose={onCerrar} maxWidth="sm" fullWidth>
      <DialogTitle>{nuevo ? 'Nuevo usuario' : `Editar ${inicial.usuario}`}</DialogTitle>
      <DialogContent>
        <Stack spacing={2} sx={{ mt: 1 }}>
          <TextField label="Nombre" value={f.nombre} onChange={(e) => setF({ ...f, nombre: e.target.value })} />
          {nuevo && (
            <TextField
              label="Usuario (minúsculas, sin espacios)"
              value={f.usuario}
              onChange={(e) => setF({ ...f, usuario: e.target.value.toLowerCase() })}
            />
          )}
          <TextField
            type="password"
            label={nuevo ? 'Clave (mínimo 8)' : 'Nueva clave (dejar vacío para no cambiar)'}
            value={f.clave}
            onChange={(e) => setF({ ...f, clave: e.target.value })}
          />
          {nuevo ? (
            <TextField select label="Rol" value={f.rol} onChange={(e) => setF({ ...f, rol: e.target.value as Rol })}>
              {Object.entries(ROLES).map(([v, t]) => (
                <MenuItem key={v} value={v}>
                  {t}
                </MenuItem>
              ))}
            </TextField>
          ) : (
            <TextField select label="Estado" value={f.estado} onChange={(e) => setF({ ...f, estado: e.target.value as 'ACTIVO' })}>
              <MenuItem value="ACTIVO">Activo</MenuItem>
              <MenuItem value="INACTIVO">Inactivo (no puede entrar)</MenuItem>
            </TextField>
          )}
          {esCobrador && (
            <>
              {nuevo && (
                <Stack direction="row" spacing={2}>
                  <TextField label="Cédula" value={f.cedula} onChange={(e) => setF({ ...f, cedula: e.target.value })} sx={{ flex: 1 }} />
                  <TextField
                    label="Prefijo de recibo (ej. R1)"
                    value={f.prefijoRecibo}
                    onChange={(e) => setF({ ...f, prefijoRecibo: e.target.value.toUpperCase() })}
                    sx={{ flex: 1 }}
                  />
                </Stack>
              )}
              <TextField label="Teléfono" value={f.telefono} onChange={(e) => setF({ ...f, telefono: e.target.value })} />
              <TextField select label="Ruta" value={f.rutaId} onChange={(e) => setF({ ...f, rutaId: e.target.value })}>
                {rutas.data?.map((r) => (
                  <MenuItem key={r.id} value={r.id}>
                    {r.nombre}
                  </MenuItem>
                ))}
              </TextField>
            </>
          )}
        </Stack>
        <MensajeError error={guardar.error} />
      </DialogContent>
      <DialogActions>
        <Button onClick={onCerrar}>Cancelar</Button>
        <Button
          variant="contained"
          disabled={guardar.isPending || !f.nombre || (nuevo && (!f.usuario || f.clave.length < 8 || (esCobrador && (!f.cedula || !f.prefijoRecibo))))}
          onClick={() => guardar.mutate()}
        >
          Guardar
        </Button>
      </DialogActions>
    </Dialog>
  )
}
