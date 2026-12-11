# Despliegue en producción (Railway)

Un solo servicio sirve la API (`/api/...`) y la web de la secretaría desde el mismo dominio,
con HTTPS. La base es un PostgreSQL de Railway accesible solo por la red privada.

## 1. Crear el proyecto

1. En Railway: **New Project → Deploy from GitHub repo** y elija este repositorio (rama `main`).
   Railway lee `railway.json` y construye con el `Dockerfile` de la raíz.
2. En el mismo proyecto: **New → Database → PostgreSQL**.

## 2. Variables del servicio de la API

| Variable | Valor |
|---|---|
| `DATABASE_URL` | `${{Postgres.DATABASE_URL}}` (la dirección **privada**, no la pública) |
| `JWT_SECRET` | 48 bytes aleatorios: `node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"` |
| `JWT_EXPIRES_IN` | `12h` (sesión de la web) |
| `JWT_EXPIRES_IN_COBRADOR` | `7d` (sesión del cobrador sin señal) |

`NODE_ENV=production` y `WEB_DIR` ya vienen en la imagen. La API **no arranca** si `JWT_SECRET`
tiene menos de 32 caracteres o es el de ejemplo.

Luego en **Settings → Networking → Generate Domain** para obtener la dirección
(`https://<nombre>.up.railway.app`). Las migraciones se aplican solas en cada despliegue
al arrancar el contenedor y Railway espera a que `/api/salud` responda antes de dar tráfico.

## 3. Primer administrador

En producción el seed **solo** crea el administrador, con una clave que usted elige
(no existen `admin123`, `secre123` ni `cobra123`). Sin terminal ni SSH:

1. En el servicio de la API → **Variables**, agregue `ADMIN_CLAVE` con una clave de 12 o más
   caracteres. Railway redespliega solo; al arrancar se crea el usuario `admin`.
2. Cuando el despliegue esté en verde, **borre** la variable `ADMIN_CLAVE` (se redespliega otra
   vez, sin efecto sobre el administrador ya creado).

Si la clave tiene menos de 12 caracteres el despliegue falla y queda la versión anterior; el
error se ve en los logs. Con SSH disponible también vale
`railway ssh` y dentro `ADMIN_CLAVE='...' npm run db:seed`.

Entre a la web con `admin` y esa clave, y cree desde **Usuarios** la secretaría, las rutas y
los cobradores (claves de mínimo 8 caracteres). **Nunca** ejecute `npm run db:pruebas` contra
producción (el script lo impide).

## 4. Base de datos

- En el servicio PostgreSQL → **Settings → Networking**: elimine el **TCP Proxy** público si
  existe. La API llega por la red privada; nadie de internet debe poder conectarse a la base.
- Active los **respaldos** del volumen de PostgreSQL (Backups) con frecuencia diaria.
- Si alguna vez necesita entrar a la base desde su PC, active el proxy, haga lo necesario y
  vuelva a quitarlo.

## 5. App del cobrador

Compile la app con la dirección fija; el cobrador ya no tiene que escribirla:

```
cd app
flutter build apk --release --dart-define=API_URL=https://<nombre>.up.railway.app
```

La versión publicada solo acepta direcciones `https://`, no permite tráfico sin cifrar y
excluye sus datos de los respaldos de Android (la base local ya va cifrada).

## Qué protege esta configuración

- **Cabeceras de seguridad** (helmet): CSP estricta, HSTS, sin `X-Powered-By`, sin iframes.
- **CORS cerrado**: solo el propio dominio. Para abrir otro origen: `CORS_ORIGENES`.
- **Login**: máximo 8 intentos por usuario e IP, y 40 por IP, cada 15 minutos
  (luego responde 429). El tiempo de respuesta no revela si el usuario existe.
- **Sesiones**: cambiar la clave o desactivar a un usuario anula sus sesiones abiertas en la
  siguiente petición (reactivarlo no revive los tokens viejos). El rol y la ruta del cobrador
  se leen de la base en cada petición: moverlo de ruta le quita acceso a la anterior al instante.
- **Imagen Docker**: sin `.env`, sin la carpeta de la app, sin dependencias de desarrollo y
  ejecutándose sin privilegios de root.

## Pendiente o a criterio

- Si un teléfono se pierde o lo roban: desactive al cobrador (o cámbiele la clave) desde la web.
  Lo que ya estaba descargado en el teléfono queda en la base local cifrada.
- La web guarda el token en `localStorage`; la CSP reduce el riesgo de XSS, pero cierre sesión
  en computadoras compartidas.
- Revise periódicamente los registros de auditoría desde la web.
