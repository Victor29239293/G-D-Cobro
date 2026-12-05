import 'package:url_launcher/url_launcher.dart';

import '../datos/base_local.dart';
import '../datos/repositorio.dart';
import '../dominio/reglas.dart';
import 'comun.dart';

String textoRecibo({required Abono abono, required CreditoVista vista, required int saldo, required String cobrador}) => [
      'G&D Cobro',
      'Recibo ${abono.numeroRecibo}',
      'Fecha: ${horaEcuador(abono.fechaHora)}',
      'Cliente: ${vista.cliente.nombres} ${vista.cliente.apellidos}',
      'Crédito N.º ${vista.credito.numero}',
      'Abono: ${dinero(abono.monto)} (${abono.formaPago == 'EFECTIVO' ? 'efectivo' : 'transferencia'})',
      'Saldo pendiente: ${dinero(saldo)}',
      'Cobrador: $cobrador',
      'Gracias por su pago.',
    ].join('\n');

/// Abre WhatsApp con el recibo. Si el cliente no tiene celular válido, abre WhatsApp para elegir contacto.
Future<bool> enviarPorWhatsapp(String texto, String? telefono) {
  final numero = telefonoWhatsapp(telefono);
  final uri = Uri.parse('https://wa.me/${numero ?? ''}?text=${Uri.encodeComponent(texto)}');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}
