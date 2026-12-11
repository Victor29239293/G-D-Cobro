import { Alert, alpha, Box, Chip, LinearProgress, Snackbar, Stack, TableCell, TableRow, Typography, useTheme } from '@mui/material'
import { createContext, useContext, useEffect, useState, type ReactNode } from 'react'
import { ETIQUETA_ESTADO } from './formato'

/**
 * Estado de un crédito, cuota o abono. Los estados normales (vigente, pendiente, registrado)
 * van como texto para que las etiquetas de color solo aparezcan donde hay algo que mirar.
 */
export function EstadoChip({ estado }: { estado: string }) {
  const tema = useTheme()
  const e = ETIQUETA_ESTADO[estado] ?? { texto: estado, color: 'default' as const }
  if (e.color === 'default') {
    return (
      <Typography variant="body2" color="text.secondary" component="span">
        {e.texto}
      </Typography>
    )
  }
  const c = tema.palette[e.color].main
  return <Chip size="small" label={e.texto} sx={{ bgcolor: alpha(c, 0.1), color: c }} />
}

export function MensajeError({ error }: { error: unknown }) {
  if (!error) return null
  return <Alert severity="error" sx={{ my: 1 }}>{(error as Error).message}</Alert>
}

/** Título de la página con un dato de contexto y sus acciones. También pone el título de la pestaña. */
export function Encabezado({ titulo, detalle, children }: { titulo: ReactNode; detalle?: ReactNode; children?: ReactNode }) {
  useEffect(() => {
    if (typeof titulo === 'string') document.title = `${titulo} · G&D Cobro`
  }, [titulo])
  return (
    <Stack
      direction={{ xs: 'column', sm: 'row' }}
      spacing={2}
      sx={{ justifyContent: 'space-between', alignItems: { sm: 'flex-end' }, mb: 3 }}
    >
      <Box>
        <Typography variant="h5" component="h1">
          {titulo}
        </Typography>
        {detalle && (
          <Typography variant="body2" color="text.secondary" sx={{ mt: 0.5 }}>
            {detalle}
          </Typography>
        )}
      </Box>
      {children && (
        <Stack direction="row" spacing={1} className="no-imprimir" sx={{ alignItems: 'center', flexWrap: 'wrap' }} useFlexGap>
          {children}
        </Stack>
      )}
    </Stack>
  )
}

/** Barra fina sobre la tabla mientras llegan los datos (sin vaciar lo que ya se ve). */
export function Cargando({ activo }: { activo: boolean }) {
  return <LinearProgress sx={{ height: 2, visibility: activo ? 'visible' : 'hidden' }} />
}

/** Fila que explica una tabla vacía y, si sirve, ofrece qué hacer. */
export function FilaVacia({ columnas, texto, children }: { columnas: number; texto: string; children?: ReactNode }) {
  return (
    <TableRow>
      <TableCell colSpan={columnas} sx={{ py: 6, textAlign: 'center' }}>
        <Typography color="text.secondary">{texto}</Typography>
        {children && <Box sx={{ mt: 1.5 }}>{children}</Box>}
      </TableCell>
    </TableRow>
  )
}

/** Devuelve el valor después de una pausa al escribir, para no consultar la API en cada tecla. */
// eslint-disable-next-line react-refresh/only-export-components
export function useRetardado<T>(valor: T, ms = 300) {
  const [retardado, setRetardado] = useState(valor)
  useEffect(() => {
    const t = setTimeout(() => setRetardado(valor), ms)
    return () => clearTimeout(t)
  }, [valor, ms])
  return retardado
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
