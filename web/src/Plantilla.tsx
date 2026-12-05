import { AccountBalanceWallet, Assignment, Group, Logout, Map, People, PointOfSale, UploadFile } from '@mui/icons-material'
import {
  AppBar,
  Box,
  Drawer,
  IconButton,
  List,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  Toolbar,
  Tooltip,
  Typography,
} from '@mui/material'
import { NavLink, Navigate, Outlet } from 'react-router'
import { useSesion } from './sesion'

const ANCHO = 220

const MENU = [
  { a: '/clientes', texto: 'Clientes', icono: <People /> },
  { a: '/creditos', texto: 'Créditos', icono: <Assignment /> },
  { a: '/creditos/nuevo', texto: 'Nuevo crédito', icono: <AccountBalanceWallet /> },
  { a: '/caja', texto: 'Cuadre de caja', icono: <PointOfSale /> },
  { a: '/rutas', texto: 'Rutas y sectores', icono: <Map /> },
  { a: '/importar', texto: 'Carga inicial', icono: <UploadFile /> },
  { a: '/usuarios', texto: 'Usuarios', icono: <Group />, soloAdmin: true },
]

export function Plantilla() {
  const { sesion, salir } = useSesion()
  if (!sesion) return <Navigate to="/login" replace />

  return (
    <Box sx={{ display: 'flex' }}>
      <AppBar position="fixed" className="no-imprimir" sx={{ zIndex: (t) => t.zIndex.drawer + 1 }}>
        <Toolbar>
          <Typography variant="h6" sx={{ flexGrow: 1 }}>
            G&amp;D Cobro
          </Typography>
          <Typography variant="body2" sx={{ mr: 1 }}>
            {sesion.nombre}
          </Typography>
          <Tooltip title="Salir">
            <IconButton color="inherit" onClick={salir}>
              <Logout />
            </IconButton>
          </Tooltip>
        </Toolbar>
      </AppBar>
      <Drawer
        variant="permanent"
        className="no-imprimir"
        sx={{ width: ANCHO, flexShrink: 0, '& .MuiDrawer-paper': { width: ANCHO, boxSizing: 'border-box' } }}
      >
        <Toolbar />
        <List>
          {MENU.filter((m) => !m.soloAdmin || sesion.rol === 'ADMINISTRADOR').map((m) => (
            <ListItemButton key={m.a} component={NavLink} to={m.a} end sx={{ '&.active': { bgcolor: 'action.selected' } }}>
              <ListItemIcon>{m.icono}</ListItemIcon>
              <ListItemText primary={m.texto} />
            </ListItemButton>
          ))}
        </List>
      </Drawer>
      <Box component="main" sx={{ flexGrow: 1, p: 3, minWidth: 0 }}>
        <Toolbar className="no-imprimir" />
        <Outlet />
      </Box>
    </Box>
  )
}
