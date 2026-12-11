import { alpha, createTheme } from '@mui/material'
import { esES } from '@mui/material/locale'

const primario = '#1d4e89'
const borde = '#e2e6ec'

/** Tema de la web: el azul de la marca, superficies planas con borde y cifras alineadas. */
export const tema = createTheme(
  {
    palette: {
      primary: { main: primario },
      background: { default: '#f5f6f8', paper: '#ffffff' },
      text: { primary: '#1b2230', secondary: '#5a6372' },
      divider: borde,
      success: { main: '#1b6c3a' },
      warning: { main: '#9a5b00' },
      error: { main: '#b3261e' },
    },
    shape: { borderRadius: 10 },
    typography: {
      fontFamily: '"Inter Variable", system-ui, "Segoe UI", sans-serif',
      h5: { fontSize: '1.5rem', fontWeight: 650, letterSpacing: '-0.015em' },
      h6: { fontSize: '1.05rem', fontWeight: 600, letterSpacing: '-0.005em' },
      subtitle2: { fontWeight: 600 },
      button: { textTransform: 'none', fontWeight: 600, letterSpacing: 0 },
      overline: { fontWeight: 600, letterSpacing: '0.06em', lineHeight: 2 },
    },
    components: {
      MuiCssBaseline: {
        styleOverrides: {
          body: { fontFeatureSettings: '"cv11"' },
          a: { color: primario, textDecoration: 'none', fontWeight: 500 },
          'a:hover': { textDecoration: 'underline', textUnderlineOffset: '3px' },
          '::selection': { backgroundColor: alpha(primario, 0.18) },
          ':focus-visible': { outline: `2px solid ${primario}`, outlineOffset: 2 },
        },
      },
      // Tablas y tarjetas: planas, con borde fino. Los diálogos y menús conservan su sombra.
      MuiPaper: { styleOverrides: { elevation1: { boxShadow: 'none', border: `1px solid ${borde}` } } },
      MuiButton: { defaultProps: { disableElevation: true } },
      MuiTextField: { defaultProps: { size: 'small' } },
      MuiTableCell: {
        styleOverrides: {
          root: { fontVariantNumeric: 'tabular-nums', borderColor: borde },
          head: { fontWeight: 600, fontSize: '0.8rem', color: '#5a6372', backgroundColor: '#f8f9fb', whiteSpace: 'nowrap' },
        },
      },
      MuiTableRow: { styleOverrides: { root: { '&:last-child td': { borderBottom: 0 } } } },
      MuiChip: { styleOverrides: { root: { fontWeight: 600 }, sizeSmall: { height: 24 } } },
      MuiDialogTitle: { styleOverrides: { root: { fontWeight: 650 } } },
      MuiAlert: { styleOverrides: { root: { alignItems: 'center' } } },
    },
  },
  esES,
)
