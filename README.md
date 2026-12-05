# G&D Cobro

Sistema de créditos y cobranza para reemplazar las cartillas de papel del almacén.

| Carpeta | Qué es | Estado |
| --- | --- | --- |
| `api/` | API en NestJS 12 + Prisma 7 + PostgreSQL | Créditos, abonos, sincronización, cuadre de caja, importación |
| `web/` | Web de la secretaría en React + MUI | Clientes, créditos, cartilla, cuadre de caja, carga inicial |
| `app/` | App de cobradores en Flutter, sin conexión con sincronización | Lista del día con repaso, cartilla, abonos, recibo por WhatsApp, resumen |

## Arrancar en local

Requisitos: Node 22 o superior y Docker (o un PostgreSQL 16 propio).

```bash
docker compose up -d            # PostgreSQL en localhost:5432
cd api
cp .env.example .env
npm install                     # también genera el cliente de Prisma
npm run db:migrate              # crea las tablas
npm run db:seed                 # admin, secretaria, 3 rutas y 3 cobradores de prueba
npm run start:dev               # http://localhost:3000/api/salud

cd ../web
npm install
npm run dev                     # http://localhost:5173
```

Usuarios de prueba: `admin` / `admin123`, `secretaria` / `secre123`, `cobrador1..3` / `cobra123`.

## Pruebas

```bash
cd api
npm test            # reglas de negocio (cuotas, abonos, atrasos)
npm run test:e2e    # flujo completo contra la base, requiere el seed
```

## Reglas de negocio implementadas

- Crédito tipo 12 × $40 = $480, sin interés ni recargo. Entrada opcional aparte.
- La frecuencia (semanal $10, quincenal $20, mensual $40) solo indica cada cuánto se cobra y se puede cambiar.
- Una cuota por mes; vence a fin de mes, empezando el mes siguiente al crédito (por confirmar).
- Cada abono se aplica primero a la cuota más antigua; si al terminar el mes falta algo, el crédito queda en mora.
- Los abonos nunca se borran: solo la secretaría o el administrador los anulan, con motivo y auditoría.
- El cobrador solo ve y cobra créditos de su ruta (filtro en el servidor).
- La sincronización es idempotente por UUID: reenviar un abono no lo duplica.
