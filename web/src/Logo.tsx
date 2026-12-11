import { Box, Typography } from '@mui/material'

/** Isotipo del almacén: techo sobre las iniciales G&D. Es el mismo dibujo que public/favicon.svg. */
export function Isotipo({ tamano = 36 }: { tamano?: number }) {
  return (
    <Box component="svg" viewBox="0 0 64 64" width={tamano} height={tamano} role="img" aria-label="Almacén G&D" sx={{ flexShrink: 0 }}>
      <rect width="64" height="64" rx="14" fill="#1d4e89" />
      <path d="M13 25 32 12l19 13" fill="none" stroke="#f2b33d" strokeWidth="4.5" strokeLinecap="round" strokeLinejoin="round" />
      <text x="32" y="49" textAnchor="middle" fontFamily="inherit" fontSize="20" fontWeight="800" letterSpacing="-0.5" fill="#ffffff">
        G&amp;D
      </text>
    </Box>
  )
}

/** Isotipo con el nombre del sistema, para el menú y el ingreso. */
export function Logo({ tamano = 36, grande = false }: { tamano?: number; grande?: boolean }) {
  return (
    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.25 }}>
      <Isotipo tamano={tamano} />
      <Box sx={{ lineHeight: 1.1 }}>
        <Typography
          component="span"
          sx={{ display: 'block', fontWeight: 700, color: 'primary.main', letterSpacing: '-0.02em', fontSize: grande ? '1.5rem' : '1.1rem' }}
        >
          G&amp;D Cobro
        </Typography>
        <Typography component="span" sx={{ display: 'block', color: 'text.secondary', fontSize: grande ? '0.9rem' : '0.75rem' }}>
          Almacén G&amp;D
        </Typography>
      </Box>
    </Box>
  )
}
