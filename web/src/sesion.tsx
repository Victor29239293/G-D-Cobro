import { createContext, useContext, useState, type ReactNode } from 'react'
import { api, token, type Rol } from './api'

interface Sesion {
  id: string
  nombre: string
  rol: Rol
}

interface ContextoSesion {
  sesion: Sesion | null
  entrar: (usuario: string, clave: string) => Promise<void>
  salir: () => void
}

const CLAVE = 'gd-cobro-sesion'
const Contexto = createContext<ContextoSesion | null>(null)

export function ProveedorSesion({ children }: { children: ReactNode }) {
  const [sesion, setSesion] = useState<Sesion | null>(() => {
    const guardada = localStorage.getItem(CLAVE)
    return guardada && token.obtener() ? (JSON.parse(guardada) as Sesion) : null
  })

  const entrar = async (usuario: string, clave: string) => {
    const res = await api<{ accessToken: string; usuario: Sesion }>('/auth/login', { cuerpo: { usuario, clave } })
    if (res.usuario.rol === 'COBRADOR') throw new Error('Los cobradores usan la app del teléfono')
    token.guardar(res.accessToken)
    localStorage.setItem(CLAVE, JSON.stringify(res.usuario))
    setSesion(res.usuario)
  }

  const salir = () => {
    token.borrar()
    localStorage.removeItem(CLAVE)
    setSesion(null)
  }

  return <Contexto.Provider value={{ sesion, entrar, salir }}>{children}</Contexto.Provider>
}

// eslint-disable-next-line react-refresh/only-export-components
export function useSesion() {
  const ctx = useContext(Contexto)
  if (!ctx) throw new Error('useSesion fuera de ProveedorSesion')
  return ctx
}
