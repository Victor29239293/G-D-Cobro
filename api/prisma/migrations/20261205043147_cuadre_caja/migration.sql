-- CreateTable
CREATE TABLE "entrega_caja" (
    "id" UUID NOT NULL,
    "cobrador_id" UUID NOT NULL,
    "fecha" DATE NOT NULL,
    "total_efectivo" DECIMAL(12,2) NOT NULL,
    "total_transferencia" DECIMAL(12,2) NOT NULL,
    "efectivo_entregado" DECIMAL(12,2) NOT NULL,
    "diferencia" DECIMAL(12,2) NOT NULL,
    "observacion" TEXT,
    "recibido_por_id" UUID NOT NULL,
    "creado_en" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "entrega_caja_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "entrega_caja_cobrador_id_fecha_key" ON "entrega_caja"("cobrador_id", "fecha");

-- AddForeignKey
ALTER TABLE "entrega_caja" ADD CONSTRAINT "entrega_caja_cobrador_id_fkey" FOREIGN KEY ("cobrador_id") REFERENCES "cobrador"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "entrega_caja" ADD CONSTRAINT "entrega_caja_recibido_por_id_fkey" FOREIGN KEY ("recibido_por_id") REFERENCES "usuario"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
