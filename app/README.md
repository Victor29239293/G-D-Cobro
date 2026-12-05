# App de cobradores

Flutter (3.50 o superior) para Android. Funciona sin señal: todo se guarda en el teléfono y se sincroniza cuando hay conexión.

```bash
cd app
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:3000   # emulador; en un teléfono real use la IP de su PC
flutter test                                             # reglas, base local, cifrado
flutter test test/integracion_api_test.dart --dart-define=API_URL=http://localhost:3000   # contra la API con el seed
```

Entrar con `cobrador1` / `cobra123` (seed de la API). La dirección del servidor también se puede cambiar en la pantalla de ingreso.

## Qué hace

- **Ingreso** con usuario y clave. La sesión dura 7 días y se mantiene sin señal. Si la secretaría desactiva al cobrador, deja de sincronizar.
- **Lista del día**: clientes de su ruta agrupados por sector, con lo que falta del mes y lo atrasado resaltados. En **día de repaso** solo aparecen quienes no pagaron desde el último día de cobro. La búsqueda por nombre, cédula o número de crédito muestra a todos.
- **Cartilla**: artículos con serie, plan, saldo, cuotas y abonos (con marca de pendiente de subir o rechazado).
- **Registrar abono**: monto sugerido según la frecuencia ($10 semanal, $20 quincenal, $40 mensual en un 12 × 40), efectivo o transferencia, ubicación como prueba de visita. Se aplica de inmediato en el teléfono y queda en la cola.
- **Recibo** con número `<prefijo>-<correlativo>` (no se repite aunque no haya señal) para enviar por WhatsApp o copiar.
- **Visita sin pago**: no estaba, promete pagar (con fecha), no tiene dinero u otro.
- **Sincronización**: automática cada 2 minutos, al volver a la app y después de cada cobro, más el botón con el número de pendientes. Primero sube (el servidor ignora repetidos por UUID) y luego baja los cambios. Si el servidor rechaza algo, se ve en el resumen.
- **Resumen del día**: efectivo a entregar, transferencias, número de abonos y visitas.

## Detalles técnicos

- Base local con Drift sobre SQLite3MultipleCiphers (`hooks.user_defines` en `pubspec.yaml`), cifrada con una clave aleatoria guardada en el almacén seguro de Android.
- Estado con Riverpod, HTTP con Dio.
- `lib/dominio/reglas.dart` replica las reglas de la API (centavos, cuota más antigua primero, atrasos).
- `lib/datos/base_local.g.dart` es generado: tras cambiar tablas, `dart run build_runner build`.
- En modo debug se permite `http` para la API local; en producción la API debe ir por `https`.
