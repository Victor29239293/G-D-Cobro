import '@fontsource-variable/inter'
import { CssBaseline, ThemeProvider } from '@mui/material'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter, Navigate, Route, Routes } from 'react-router'
import { ProveedorAvisos } from './comun'
import './index.css'
import { Caja } from './paginas/Caja'
import { Cartilla } from './paginas/Cartilla'
import { Clientes } from './paginas/Clientes'
import { Creditos } from './paginas/Creditos'
import { DigitarCartilla } from './paginas/DigitarCartilla'
import { Importar } from './paginas/Importar'
import { Login } from './paginas/Login'
import { NuevoCredito } from './paginas/NuevoCredito'
import { Rutas } from './paginas/Rutas'
import { Usuarios } from './paginas/Usuarios'
import { Plantilla } from './Plantilla'
import { ProveedorSesion } from './sesion'
import { tema } from './tema'
const clienteConsultas = new QueryClient({ defaultOptions: { queries: { retry: 1, refetchOnWindowFocus: false } } })

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <ThemeProvider theme={tema}>
      <CssBaseline />
      <QueryClientProvider client={clienteConsultas}>
        <ProveedorSesion>
          <ProveedorAvisos>
            <BrowserRouter>
              <Routes>
                <Route path="/login" element={<Login />} />
                <Route element={<Plantilla />}>
                  <Route index element={<Navigate to="/creditos" replace />} />
                  <Route path="clientes" element={<Clientes />} />
                  <Route path="creditos" element={<Creditos />} />
                  <Route path="creditos/nuevo" element={<NuevoCredito />} />
                  <Route path="creditos/:id" element={<Cartilla />} />
                  <Route path="caja" element={<Caja />} />
                  <Route path="rutas" element={<Rutas />} />
                  <Route path="importar" element={<Importar />} />
                  <Route path="digitar" element={<DigitarCartilla />} />
                  <Route path="usuarios" element={<Usuarios />} />
                </Route>
              </Routes>
            </BrowserRouter>
          </ProveedorAvisos>
        </ProveedorSesion>
      </QueryClientProvider>
    </ThemeProvider>
  </StrictMode>,
)
