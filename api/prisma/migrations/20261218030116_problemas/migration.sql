-- CreateEnum
CREATE TYPE "TipoProblema" AS ENUM ('NO_UBICADO', 'SE_MUDO', 'NO_QUIERE_PAGAR', 'RECLAMO_SALDO', 'ARTICULO_DANADO', 'OTRO');

-- CreateEnum
CREATE TYPE "EstadoProblema" AS ENUM ('ABIERTO', 'EN_PROCESO', 'RESUELTO');

-- CreateTable
CREATE TABLE "problema" (
    "id" UUID NOT NULL,
    "cliente_id" UUID NOT NULL,
    "credito_id" UUID,
    "cobrador_id" UUID NOT NULL,
    "tipo" "TipoProblema" NOT NULL,
    "descripcion" TEXT NOT NULL,
    "fecha_hora" TIMESTAMP(3) NOT NULL,
    "recibido_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "latitud" DECIMAL(9,6),
    "longitud" DECIMAL(9,6),
    "estado" "EstadoProblema" NOT NULL DEFAULT 'ABIERTO',
    "atendido_por_id" UUID,
    "resolucion" TEXT,
    "resuelto_en" TIMESTAMP(3),
    "actualizado_en" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "problema_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "problema_estado_fecha_hora_idx" ON "problema"("estado", "fecha_hora");

-- CreateIndex
CREATE INDEX "problema_cliente_id_idx" ON "problema"("cliente_id");

-- AddForeignKey
ALTER TABLE "problema" ADD CONSTRAINT "problema_cliente_id_fkey" FOREIGN KEY ("cliente_id") REFERENCES "cliente"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "problema" ADD CONSTRAINT "problema_credito_id_fkey" FOREIGN KEY ("credito_id") REFERENCES "credito"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "problema" ADD CONSTRAINT "problema_cobrador_id_fkey" FOREIGN KEY ("cobrador_id") REFERENCES "cobrador"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "problema" ADD CONSTRAINT "problema_atendido_por_id_fkey" FOREIGN KEY ("atendido_por_id") REFERENCES "usuario"("id") ON DELETE SET NULL ON UPDATE CASCADE;
