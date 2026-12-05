# API

NestJS 12 (ESM) + Prisma 7 (adaptador `pg`) + PostgreSQL. Prefijo de rutas: `/api`.

## Endpoints

| Método y ruta | Rol | Descripción |
| --- | --- | --- |
| `POST /auth/login` | público | Devuelve `accessToken` (JWT) |
| `GET /auth/yo` | todos | Datos de la sesión |
| `GET/POST/PATCH /usuarios` | admin | Alta de secretarias y cobradores, clave, estado, ruta |
| `GET/POST/PATCH /rutas`, `POST/PATCH /sectores` | admin, secretaria | Rutas con días de cobro y repaso, sectores ordenados |
| `GET /clientes?q=` · `GET /clientes/:id` | todos (cobrador: su ruta) | Buscar por cédula o nombre |
| `POST/PATCH /clientes` | admin, secretaria | |
| `GET/POST/PATCH /articulos` | admin, secretaria | Catálogo |
| `GET /creditos` · `GET /creditos/:id` | todos (cobrador: su ruta) | `:id` es la cartilla digital con resumen calculado |
| `POST /creditos` | admin, secretaria | Genera las cuotas |
| `PATCH /creditos/:id/frecuencia` | admin, secretaria | Cambiar semanal / quincenal / mensual |
| `POST /creditos/recalcular-mora` | admin, secretaria | Marca créditos en mora (luego será tarea diaria) |
| `GET /abonos` · `GET /abonos/resumen-dia?fecha=` | todos | Base del cuadre de caja |
| `POST /abonos` | todos | Idempotente por `id` (UUID) |
| `POST /abonos/:id/anular` | admin, secretaria | Con motivo |
| `POST /visitas` | cobrador | Visitas sin pago, promesas |
| `GET /sync/bajada` · `POST /sync/subida` | cobrador | Ver `app/README.md` |

## Estructura

- `prisma/schema.prisma`: modelo de datos. Dinero en `numeric(12,2)`, fechas en UTC.
- `src/dominio/`: reglas puras (cuotas, reparto de abonos, atrasos), en centavos y con pruebas.
- `src/<módulo>/`: controlador, servicio y DTOs por módulo.
