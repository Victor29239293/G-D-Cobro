# App de cobradores

Flutter + Drift (SQLite cifrado) + Riverpod o Bloc + Dio. Se construye en la fase 2.

Contrato de sincronización ya disponible en la API:

- `GET /api/sync/bajada?desde=<servidorHora>`: clientes, créditos vigentes, cuotas y abonos de la ruta del cobrador. Sin `desde` baja todo; con `desde` solo lo que cambió. Guardar `servidorHora` para la próxima bajada.
- `POST /api/sync/subida` con `{ abonos: [...], visitas: [...] }`: cada registro lleva un UUID generado en el teléfono. La respuesta dice por cada uno `APLICADO`, `DUPLICADO` (ya estaba, se puede marcar como sincronizado) o `RECHAZADO` (con `error`), y devuelve los créditos actualizados.
- Número de recibo: `<prefijoRecibo>-<correlativo>`, por ejemplo `R1-125`. El prefijo y el último correlativo confirmado vienen en `bajada.cobrador`.
