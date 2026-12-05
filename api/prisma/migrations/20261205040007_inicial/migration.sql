-- CreateEnum
CREATE TYPE "Rol" AS ENUM ('ADMINISTRADOR', 'SECRETARIA', 'COBRADOR');

-- CreateEnum
CREATE TYPE "EstadoRegistro" AS ENUM ('ACTIVO', 'INACTIVO');

-- CreateEnum
CREATE TYPE "Frecuencia" AS ENUM ('SEMANAL', 'QUINCENAL', 'MENSUAL');

-- CreateEnum
CREATE TYPE "EstadoCredito" AS ENUM ('VIGENTE', 'EN_MORA', 'CANCELADO', 'ANULADO');

-- CreateEnum
CREATE TYPE "EstadoCuota" AS ENUM ('PENDIENTE', 'PARCIAL', 'PAGADA', 'VENCIDA');

-- CreateEnum
CREATE TYPE "FormaPago" AS ENUM ('EFECTIVO', 'TRANSFERENCIA');

-- CreateEnum
CREATE TYPE "EstadoAbono" AS ENUM ('REGISTRADO', 'ANULADO');

-- CreateEnum
CREATE TYPE "ResultadoVisita" AS ENUM ('PAGO', 'NO_ESTABA', 'PROMESA_PAGO', 'SIN_DINERO', 'OTRO');

-- CreateTable
CREATE TABLE "usuario" (
    "id" UUID NOT NULL,
    "nombre" TEXT NOT NULL,
    "usuario" TEXT NOT NULL,
    "clave_hash" TEXT NOT NULL,
    "rol" "Rol" NOT NULL,
    "estado" "EstadoRegistro" NOT NULL DEFAULT 'ACTIVO',
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "usuario_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cobrador" (
    "id" UUID NOT NULL,
    "usuario_id" UUID NOT NULL,
    "cedula" TEXT NOT NULL,
    "telefono" TEXT,
    "prefijo_recibo" TEXT NOT NULL,
    "ultimo_recibo" INTEGER NOT NULL DEFAULT 0,
    "ruta_id" UUID,
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cobrador_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ruta" (
    "id" UUID NOT NULL,
    "nombre" TEXT NOT NULL,
    "grupo_cobro" TEXT NOT NULL,
    "dias_cobro" INTEGER[],
    "dias_repaso" INTEGER[],
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ruta_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sector" (
    "id" UUID NOT NULL,
    "nombre" TEXT NOT NULL,
    "ruta_id" UUID NOT NULL,
    "orden" INTEGER NOT NULL DEFAULT 0,
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "sector_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cliente" (
    "id" UUID NOT NULL,
    "cedula" TEXT NOT NULL,
    "nombres" TEXT NOT NULL,
    "apellidos" TEXT NOT NULL,
    "telefono" TEXT,
    "direccion" TEXT NOT NULL,
    "referencia" TEXT,
    "sector_id" UUID NOT NULL,
    "latitud" DECIMAL(9,6),
    "longitud" DECIMAL(9,6),
    "estado" "EstadoRegistro" NOT NULL DEFAULT 'ACTIVO',
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cliente_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "articulo" (
    "id" UUID NOT NULL,
    "descripcion" TEXT NOT NULL,
    "marca" TEXT,
    "modelo" TEXT,
    "precio_contado" DECIMAL(12,2),
    "precio_credito" DECIMAL(12,2),
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "articulo_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "credito" (
    "id" UUID NOT NULL,
    "numero" SERIAL NOT NULL,
    "cliente_id" UUID NOT NULL,
    "fecha_credito" DATE NOT NULL,
    "monto_total" DECIMAL(12,2) NOT NULL,
    "entrada" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "frecuencia" "Frecuencia" NOT NULL,
    "plazo" INTEGER NOT NULL,
    "valor_cuota_mensual" DECIMAL(12,2) NOT NULL,
    "saldo" DECIMAL(12,2) NOT NULL,
    "cobrador_id" UUID,
    "estado" "EstadoCredito" NOT NULL DEFAULT 'VIGENTE',
    "observacion" TEXT,
    "creado_por_id" UUID,
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "credito_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "detalle_credito" (
    "id" UUID NOT NULL,
    "credito_id" UUID NOT NULL,
    "articulo_id" UUID NOT NULL,
    "serie" TEXT,
    "precio" DECIMAL(12,2) NOT NULL,

    CONSTRAINT "detalle_credito_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cuota" (
    "id" UUID NOT NULL,
    "credito_id" UUID NOT NULL,
    "numero" INTEGER NOT NULL,
    "fecha_vencimiento" DATE NOT NULL,
    "valor" DECIMAL(12,2) NOT NULL,
    "valor_pagado" DECIMAL(12,2) NOT NULL DEFAULT 0,
    "estado" "EstadoCuota" NOT NULL DEFAULT 'PENDIENTE',
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cuota_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "abono" (
    "id" UUID NOT NULL,
    "credito_id" UUID NOT NULL,
    "cobrador_id" UUID,
    "fecha_hora" TIMESTAMP(3) NOT NULL,
    "recibido_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "monto" DECIMAL(12,2) NOT NULL,
    "forma_pago" "FormaPago" NOT NULL DEFAULT 'EFECTIVO',
    "numero_recibo" TEXT NOT NULL,
    "latitud" DECIMAL(9,6),
    "longitud" DECIMAL(9,6),
    "observacion" TEXT,
    "estado" "EstadoAbono" NOT NULL DEFAULT 'REGISTRADO',
    "anulado_por_id" UUID,
    "anulado_en" TIMESTAMP(3),
    "motivo_anulacion" TEXT,
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "abono_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "aplicacion_abono" (
    "id" UUID NOT NULL,
    "abono_id" UUID NOT NULL,
    "cuota_id" UUID NOT NULL,
    "monto" DECIMAL(12,2) NOT NULL,

    CONSTRAINT "aplicacion_abono_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "visita" (
    "id" UUID NOT NULL,
    "cliente_id" UUID NOT NULL,
    "credito_id" UUID,
    "cobrador_id" UUID NOT NULL,
    "fecha_hora" TIMESTAMP(3) NOT NULL,
    "recibido_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "resultado" "ResultadoVisita" NOT NULL,
    "fecha_promesa" DATE,
    "observacion" TEXT,
    "latitud" DECIMAL(9,6),
    "longitud" DECIMAL(9,6),
    "abono_id" UUID,

    CONSTRAINT "visita_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "auditoria" (
    "id" BIGSERIAL NOT NULL,
    "usuario_id" UUID,
    "entidad" TEXT NOT NULL,
    "entidad_id" TEXT NOT NULL,
    "accion" TEXT NOT NULL,
    "datos" JSONB,
    "fecha" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "auditoria_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "usuario_usuario_key" ON "usuario"("usuario");

-- CreateIndex
CREATE UNIQUE INDEX "cobrador_usuario_id_key" ON "cobrador"("usuario_id");

-- CreateIndex
CREATE UNIQUE INDEX "cobrador_cedula_key" ON "cobrador"("cedula");

-- CreateIndex
CREATE UNIQUE INDEX "cobrador_prefijo_recibo_key" ON "cobrador"("prefijo_recibo");

-- CreateIndex
CREATE UNIQUE INDEX "ruta_nombre_key" ON "ruta"("nombre");

-- CreateIndex
CREATE UNIQUE INDEX "sector_ruta_id_nombre_key" ON "sector"("ruta_id", "nombre");

-- CreateIndex
CREATE UNIQUE INDEX "cliente_cedula_key" ON "cliente"("cedula");

-- CreateIndex
CREATE INDEX "cliente_sector_id_idx" ON "cliente"("sector_id");

-- CreateIndex
CREATE INDEX "cliente_apellidos_nombres_idx" ON "cliente"("apellidos", "nombres");

-- CreateIndex
CREATE UNIQUE INDEX "credito_numero_key" ON "credito"("numero");

-- CreateIndex
CREATE INDEX "credito_cliente_id_idx" ON "credito"("cliente_id");

-- CreateIndex
CREATE INDEX "credito_estado_idx" ON "credito"("estado");

-- CreateIndex
CREATE INDEX "detalle_credito_credito_id_idx" ON "detalle_credito"("credito_id");

-- CreateIndex
CREATE UNIQUE INDEX "cuota_credito_id_numero_key" ON "cuota"("credito_id", "numero");

-- CreateIndex
CREATE UNIQUE INDEX "abono_numero_recibo_key" ON "abono"("numero_recibo");

-- CreateIndex
CREATE INDEX "abono_credito_id_idx" ON "abono"("credito_id");

-- CreateIndex
CREATE INDEX "abono_cobrador_id_fecha_hora_idx" ON "abono"("cobrador_id", "fecha_hora");

-- CreateIndex
CREATE UNIQUE INDEX "aplicacion_abono_abono_id_cuota_id_key" ON "aplicacion_abono"("abono_id", "cuota_id");

-- CreateIndex
CREATE UNIQUE INDEX "visita_abono_id_key" ON "visita"("abono_id");

-- CreateIndex
CREATE INDEX "visita_cobrador_id_fecha_hora_idx" ON "visita"("cobrador_id", "fecha_hora");

-- CreateIndex
CREATE INDEX "auditoria_entidad_entidad_id_idx" ON "auditoria"("entidad", "entidad_id");

-- AddForeignKey
ALTER TABLE "cobrador" ADD CONSTRAINT "cobrador_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cobrador" ADD CONSTRAINT "cobrador_ruta_id_fkey" FOREIGN KEY ("ruta_id") REFERENCES "ruta"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sector" ADD CONSTRAINT "sector_ruta_id_fkey" FOREIGN KEY ("ruta_id") REFERENCES "ruta"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cliente" ADD CONSTRAINT "cliente_sector_id_fkey" FOREIGN KEY ("sector_id") REFERENCES "sector"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credito" ADD CONSTRAINT "credito_cliente_id_fkey" FOREIGN KEY ("cliente_id") REFERENCES "cliente"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credito" ADD CONSTRAINT "credito_cobrador_id_fkey" FOREIGN KEY ("cobrador_id") REFERENCES "cobrador"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "credito" ADD CONSTRAINT "credito_creado_por_id_fkey" FOREIGN KEY ("creado_por_id") REFERENCES "usuario"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_credito" ADD CONSTRAINT "detalle_credito_credito_id_fkey" FOREIGN KEY ("credito_id") REFERENCES "credito"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detalle_credito" ADD CONSTRAINT "detalle_credito_articulo_id_fkey" FOREIGN KEY ("articulo_id") REFERENCES "articulo"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cuota" ADD CONSTRAINT "cuota_credito_id_fkey" FOREIGN KEY ("credito_id") REFERENCES "credito"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "abono" ADD CONSTRAINT "abono_credito_id_fkey" FOREIGN KEY ("credito_id") REFERENCES "credito"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "abono" ADD CONSTRAINT "abono_cobrador_id_fkey" FOREIGN KEY ("cobrador_id") REFERENCES "cobrador"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "abono" ADD CONSTRAINT "abono_anulado_por_id_fkey" FOREIGN KEY ("anulado_por_id") REFERENCES "usuario"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "aplicacion_abono" ADD CONSTRAINT "aplicacion_abono_abono_id_fkey" FOREIGN KEY ("abono_id") REFERENCES "abono"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "aplicacion_abono" ADD CONSTRAINT "aplicacion_abono_cuota_id_fkey" FOREIGN KEY ("cuota_id") REFERENCES "cuota"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "visita" ADD CONSTRAINT "visita_cliente_id_fkey" FOREIGN KEY ("cliente_id") REFERENCES "cliente"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "visita" ADD CONSTRAINT "visita_credito_id_fkey" FOREIGN KEY ("credito_id") REFERENCES "credito"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "visita" ADD CONSTRAINT "visita_cobrador_id_fkey" FOREIGN KEY ("cobrador_id") REFERENCES "cobrador"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "visita" ADD CONSTRAINT "visita_abono_id_fkey" FOREIGN KEY ("abono_id") REFERENCES "abono"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "auditoria" ADD CONSTRAINT "auditoria_usuario_id_fkey" FOREIGN KEY ("usuario_id") REFERENCES "usuario"("id") ON DELETE SET NULL ON UPDATE CASCADE;
