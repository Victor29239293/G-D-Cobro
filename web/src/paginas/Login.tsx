import { Visibility, VisibilityOff } from '@mui/icons-material'
import { Box, Button, IconButton, InputAdornment, Paper, TextField, Typography } from '@mui/material'
import { useEffect, useState, type FormEvent } from 'react'
import { Navigate } from 'react-router'
import { MensajeError } from '../comun'
import { useSesion } from '../sesion'

export function Login() {
  const { sesion, entrar } = useSesion()
  const [usuario, setUsuario] = useState('')
  const [clave, setClave] = useState('')
  const [verClave, setVerClave] = useState(false)
  const [error, setError] = useState<unknown>(null)
  const [cargando, setCargando] = useState(false)
  useEffect(() => {
    document.title = 'Ingresar · G&D Cobro'
  }, [])

  if (sesion) return <Navigate to="/" replace />

  const enviar = async (e: FormEvent) => {
    e.preventDefault()
    setCargando(true)
    setError(null)
    try {
      await entrar(usuario.trim(), clave)
    } catch (err) {
      setError(err)
    } finally {
      setCargando(false)
    }
  }

  return (
    <Box sx={{ minHeight: '100vh', display: 'grid', placeItems: 'center', bgcolor: 'background.default', p: 2 }}>
      <Box sx={{ width: '100%', maxWidth: 380 }}>
        <Typography variant="h5" component="h1" sx={{ fontWeight: 700, color: 'primary.main', letterSpacing: '-0.02em' }}>
          G&amp;D Cobro
        </Typography>
        <Typography color="text.secondary" sx={{ mb: 3 }}>
          Ingreso de secretaría y administración
        </Typography>
        <Paper component="form" onSubmit={enviar} sx={{ p: 3 }}>
          <TextField
            label="Usuario"
            name="usuario"
            fullWidth
            margin="dense"
            size="medium"
            value={usuario}
            onChange={(e) => setUsuario(e.target.value)}
            autoFocus
            autoComplete="username"
          />
          <TextField
            label="Clave"
            name="clave"
            type={verClave ? 'text' : 'password'}
            fullWidth
            margin="normal"
            size="medium"
            value={clave}
            onChange={(e) => setClave(e.target.value)}
            autoComplete="current-password"
            slotProps={{
              input: {
                endAdornment: (
                  <InputAdornment position="end">
                    <IconButton onClick={() => setVerClave(!verClave)} aria-label={verClave ? 'Ocultar clave' : 'Mostrar clave'} edge="end">
                      {verClave ? <VisibilityOff /> : <Visibility />}
                    </IconButton>
                  </InputAdornment>
                ),
              },
            }}
          />
          <MensajeError error={error} />
          <Button type="submit" variant="contained" size="large" fullWidth sx={{ mt: 2 }} disabled={cargando || !usuario || !clave}>
            {cargando ? 'Entrando…' : 'Entrar'}
          </Button>
        </Paper>
      </Box>
    </Box>
  )
}
