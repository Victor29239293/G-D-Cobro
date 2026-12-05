import { Box, Button, Paper, TextField, Typography } from '@mui/material'
import { useState, type FormEvent } from 'react'
import { Navigate } from 'react-router'
import { MensajeError } from '../comun'
import { useSesion } from '../sesion'

export function Login() {
  const { sesion, entrar } = useSesion()
  const [usuario, setUsuario] = useState('')
  const [clave, setClave] = useState('')
  const [error, setError] = useState<unknown>(null)
  const [cargando, setCargando] = useState(false)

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
    <Box sx={{ minHeight: '100vh', display: 'grid', placeItems: 'center', bgcolor: 'grey.100' }}>
      <Paper component="form" onSubmit={enviar} sx={{ p: 4, width: 340 }}>
        <Typography variant="h5" gutterBottom>
          G&amp;D Cobro
        </Typography>
        <Typography variant="body2" color="text.secondary" gutterBottom>
          Ingreso de secretaría y administración
        </Typography>
        <TextField label="Usuario" fullWidth margin="normal" value={usuario} onChange={(e) => setUsuario(e.target.value)} autoFocus />
        <TextField label="Clave" type="password" fullWidth margin="normal" value={clave} onChange={(e) => setClave(e.target.value)} />
        <MensajeError error={error} />
        <Button type="submit" variant="contained" fullWidth sx={{ mt: 2 }} disabled={cargando || !usuario || !clave}>
          Entrar
        </Button>
      </Paper>
    </Box>
  )
}
