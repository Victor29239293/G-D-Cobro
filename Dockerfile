# Imagen de producción: API NestJS + web de la secretaría servida desde el mismo dominio.
# Railway la construye desde la raíz del repositorio (ver railway.json).

# ---------- Web (Vite) ----------
FROM node:22-slim AS web
WORKDIR /web
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web/ ./
RUN npm run build

# ---------- API: compilación ----------
FROM node:22-slim AS api
WORKDIR /api
# prisma.config.ts lee DATABASE_URL; para generar el cliente basta una dirección ficticia.
ENV DATABASE_URL=postgresql://compilacion@localhost:5432/compilacion
COPY api/package.json api/package-lock.json api/prisma.config.ts ./
COPY api/prisma ./prisma
RUN npm ci
COPY api/ ./
RUN npm run build

# ---------- Ejecución ----------
FROM node:22-slim
ENV NODE_ENV=production \
    WEB_DIR=/app/public \
    PORT=3000
WORKDIR /app
COPY api/package.json api/package-lock.json api/prisma.config.ts ./
COPY api/prisma ./prisma
# Solo dependencias de producción (incluye prisma para las migraciones y tsx para el seed).
RUN DATABASE_URL=postgresql://compilacion@localhost:5432/compilacion npm ci --omit=dev \
    && npm cache clean --force
COPY --from=api /api/dist ./dist
COPY --from=web /web/dist ./public
USER node
EXPOSE 3000
# Las migraciones se aplican al arrancar (son idempotentes); si fallan, la API no arranca
# y Railway mantiene la versión anterior porque /api/salud no responde.
# Con ADMIN_CLAVE definida se crea el primer administrador (el seed no toca uno existente);
# así no hace falta SSH. Bórrela de las variables después.
CMD ["sh", "-c", "npx prisma migrate deploy && if [ -n \"$ADMIN_CLAVE\" ]; then npm run db:seed; fi && exec node dist/main.js"]
