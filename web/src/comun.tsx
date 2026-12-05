import { Alert, Chip, Snackbar } from '@mui/material'
import { createContext, useContext, useState, type ReactNode } from 'react'
import { ETIQUETA_ESTADO } from './formato'

export function EstadoChip({ estado }: { estado: string }) {
  const e = ETIQUETA_ESTADO[estado] ?? { texto: estado, color: 'default' as const }
  return <Chip size="small" label={e.texto} color={e.color} variant={e.color === 'default' ? 'outlined' : 'filled'} />
}

export function MensajeError({ error }: { error: unknown }) {
  if (!error) return null
  return <Alert severity="error" sx={{ my: 1 }}>{(error as Error).message}</Alert>
}

type Aviso = { texto: string; tipo: 'success' | 'error' }
const ContextoAviso = createContext<(texto: string, tipo?: Aviso['tipo']) => void>(() => {})

export function ProveedorAvisos({ children }: { children: ReactNode }) {
  const [aviso, setAviso] = useState<Aviso | null>(null)
  return (
    <ContextoAviso.Provider value={(texto, tipo = 'success') => setAviso({ texto, tipo })}>
      {children}
      <Snackbar open={!!aviso} autoHideDuration={4000} onClose={() => setAviso(null)} anchorOrigin={{ vertical: 'bottom', horizontal: 'center' }}>
        <Alert severity={aviso?.tipo ?? 'success'} variant="filled" onClose={() => setAviso(null)}>
          {aviso?.texto}
        </Alert>
      </Snackbar>
    </ContextoAviso.Provider>
  )
}

// eslint-disable-next-line react-refresh/only-export-components
export const useAviso = () => useContext(ContextoAviso)
