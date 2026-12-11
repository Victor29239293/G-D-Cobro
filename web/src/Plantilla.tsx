import { Add, Assignment, Group, Logout, Map, Menu, People, PointOfSale, UploadFile } from '@mui/icons-material'
import {
  alpha,
  AppBar,
  Box,
  Button,
  Drawer,
  IconButton,
  List,
  ListItemButton,
  ListItemIcon,
  ListItemText,
  ListSubheader,
  Toolbar,
  Tooltip,
  Typography,
  useMediaQuery,
  useTheme,
} from '@mui/material'
import { useState } from 'react'
import { Link, Navigate, Outlet, useLocation } from 'react-router'
import { useSesion } from './sesion'

const ANCHO = 248

const SECCIONES = [
  {
    titulo: 'Cobranza',
    items: [
      { a: '/creditos', texto: 'Créditos', icono: <Assignment /> },
      { a: '/clientes', texto: 'Clientes', icono: <People /> },
      { a: '/caja', texto: 'Cuadre de caja', icono: <PointOfSale /> },
    ],
  },
  {
    titulo: 'Configuración',
    items: [
      { a: '/rutas', texto: 'Rutas y sectores', icono: <Map /> },
      { a: '/importar', texto: 'Carga inicial', icono: <UploadFile /> },
      { a: '/usuarios', texto: 'Usuarios', icono: <Group />, soloAdmin: true },
    ],
  },
]

const ROL = { ADMINISTRADOR: 'Administración', SECRETARIA: 'Secretaría', COBRADOR: 'Cobrador' }

export function Plantilla() {
  const { sesion, salir } = useSesion()
  const tema = useTheme()
  const ancho = useMediaQuery(tema.breakpoints.up('md'))
  const [abierto, setAbierto] = useState(false)
  const { pathname } = useLocation()
  if (!sesion) return <Navigate to="/login" replace />

  // "Créditos" sigue marcado dentro de una cartilla, pero no en "Nuevo crédito", que tiene su botón.
  const activo = (a: string) => pathname === a || (pathname.startsWith(`${a}/`) && pathname !== '/creditos/nuevo')

  const menu = (
    <Box sx={{ display: 'flex', flexDirection: 'column', height: '100%' }}>
      <Box sx={{ px: 2.5, pt: 2.5, pb: 2 }}>
        <Typography variant="h6" component="p" sx={{ fontWeight: 700, color: 'primary.main', letterSpacing: '-0.02em' }}>
          G&amp;D Cobro
        </Typography>
        <Button
          component={Link}
          to="/creditos/nuevo"
          variant="contained"
          startIcon={<Add />}
          fullWidth
          sx={{ mt: 2 }}
          onClick={() => setAbierto(false)}
        >
          Nuevo crédito
        </Button>
      </Box>
      <Box component="nav" sx={{ flex: 1, overflowY: 'auto' }}>
        {SECCIONES.map((s) => (
          <List
            key={s.titulo}
            dense
            subheader={
              <ListSubheader disableSticky sx={{ lineHeight: '32px', fontSize: '0.72rem', fontWeight: 600, letterSpacing: '0.06em', textTransform: 'uppercase' }}>
                {s.titulo}
              </ListSubheader>
            }
            sx={{ px: 1.5 }}
          >
            {s.items
              .filter((m) => !m.soloAdmin || sesion.rol === 'ADMINISTRADOR')
              .map((m) => {
                const marcado = activo(m.a)
                return (
                  <ListItemButton
                    key={m.a}
                    component={Link}
                    to={m.a}
                    onClick={() => setAbierto(false)}
                    aria-current={marcado ? 'page' : undefined}
                    sx={{
                      borderRadius: 2,
                      mb: 0.25,
                      py: 0.75,
                      color: marcado ? 'primary.main' : 'text.primary',
                      bgcolor: marcado ? alpha(tema.palette.primary.main, 0.08) : undefined,
                      '&:hover': { textDecoration: 'none' },
                    }}
                  >
                    <ListItemIcon sx={{ minWidth: 36, color: marcado ? 'primary.main' : 'text.secondary' }}>{m.icono}</ListItemIcon>
                    <ListItemText primary={m.texto} slotProps={{ primary: { sx: { fontWeight: marcado ? 600 : 500, fontSize: '0.9rem' } } }} />
                  </ListItemButton>
                )
              })}
          </List>
        ))}
      </Box>
      <Box sx={{ px: 2.5, py: 2, borderTop: 1, borderColor: 'divider', display: 'flex', alignItems: 'center', gap: 1 }}>
        <Box sx={{ flex: 1, minWidth: 0 }}>
          <Typography variant="body2" sx={{ fontWeight: 600 }} noWrap>
            {sesion.nombre}
          </Typography>
          <Typography variant="caption" color="text.secondary">
            {ROL[sesion.rol]}
          </Typography>
        </Box>
        <Tooltip title="Cerrar sesión">
          <IconButton onClick={salir} aria-label="Cerrar sesión" size="small">
            <Logout fontSize="small" />
          </IconButton>
        </Tooltip>
      </Box>
    </Box>
  )

  return (
    <Box sx={{ display: 'flex', minHeight: '100vh' }}>
      {!ancho && (
        <AppBar position="fixed" color="inherit" elevation={0} className="no-imprimir" sx={{ borderBottom: 1, borderColor: 'divider' }}>
          <Toolbar>
            <IconButton edge="start" onClick={() => setAbierto(true)} aria-label="Abrir menú" sx={{ mr: 1 }}>
              <Menu />
            </IconButton>
            <Typography variant="h6" component="p" sx={{ fontWeight: 700, color: 'primary.main' }}>
              G&amp;D Cobro
            </Typography>
          </Toolbar>
        </AppBar>
      )}
      <Drawer
        variant={ancho ? 'permanent' : 'temporary'}
        open={ancho || abierto}
        onClose={() => setAbierto(false)}
        className="no-imprimir"
        sx={{ width: ancho ? ANCHO : undefined, flexShrink: 0, '& .MuiDrawer-paper': { width: ANCHO, boxSizing: 'border-box', borderColor: 'divider' } }}
      >
        {menu}
      </Drawer>
      <Box component="main" sx={{ flexGrow: 1, minWidth: 0, px: { xs: 2, md: 4 }, py: { xs: 2, md: 4 } }}>
        {!ancho && <Toolbar className="no-imprimir" />}
        <Box sx={{ maxWidth: 1360, mx: 'auto' }}>
          <Outlet />
        </Box>
      </Box>
    </Box>
  )
}
