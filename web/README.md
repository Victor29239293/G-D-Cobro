# Web de la secretaría

React 19 + Vite + MUI + TanStack Query + React Router. Todo en español y montos en USD.

```bash
cd web
npm install
npm run dev        # http://localhost:5173, redirige /api a http://localhost:3000
```

Entrar con `secretaria` / `secre123` o `admin` / `admin123` (datos del seed de la API).

| Pantalla | Qué hace |
| --- | --- |
| Clientes | Buscar por cédula o nombre, crear y editar, asignar sector |
| Créditos | Lista con filtros por estado y ruta |
| Nuevo crédito | Cliente, artículos con serie, plazo, cuota, entrada y frecuencia; genera las cuotas |
| Cartilla | Artículos, cuotas, abonos y visitas; imprimir, cambiar frecuencia, abono en oficina, anular abono |
| Cuadre de caja | Por día y cobrador: efectivo, transferencias, entrega y diferencia; avisa si dos cobradores cobraron el mismo crédito |
| Rutas y sectores | Días de cobro y de repaso, sectores en orden de recorrido |
| Carga inicial | Plantilla de Excel, revisión sin guardar y luego importación |
| Usuarios | Solo administrador: secretarias y cobradores, clave, ruta, desactivar |

En producción, servir `dist/` detrás del mismo dominio que la API (por ejemplo con Nginx), para que `/api` apunte a NestJS.
