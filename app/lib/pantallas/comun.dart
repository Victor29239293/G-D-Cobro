import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/api.dart';
import '../estado/proveedores.dart';

final formatoFecha = DateFormat('d MMM yyyy', 'es_EC');
final formatoHora = DateFormat('d MMM, HH:mm', 'es_EC');

/// Hora local de Ecuador para mostrar.
String horaEcuador(DateTime utc) => formatoHora.format(utc.toUtc().subtract(const Duration(hours: 5)));

/// Ubicación como prueba de visita. Si no hay permiso o tarda mucho, sigue sin ella.
Future<({double? lat, double? lng})> ubicacionActual() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return (lat: null, lng: null);
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) permiso = await Geolocator.requestPermission();
    if (permiso == LocationPermission.denied || permiso == LocationPermission.deniedForever) return (lat: null, lng: null);
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 8)),
    );
    return (lat: pos.latitude, lng: pos.longitude);
  } catch (_) {
    final ultima = await Geolocator.getLastKnownPosition().catchError((_) => null);
    return (lat: ultima?.latitude, lng: ultima?.longitude);
  }
}

/// Texto para el cobrador: los errores de la API ya vienen en español; el resto no se muestra crudo.
String mensajeError(Object e) => e is ErrorConexion ? e.mensaje : 'Algo salió mal. Intente de nuevo.';

void aviso(BuildContext context, String texto, {bool error = false}) {
  final colores = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(texto, style: error ? TextStyle(color: colores.onError) : null),
      backgroundColor: error ? colores.error : null,
    ));
}

/// Sincroniza y avisa el resultado. En silencio solo avisa lo rechazado.
Future<void> sincronizarConAviso(BuildContext context, WidgetRef ref, {bool silencioso = false}) async {
  final r = await ref.read(sincronizacionProvider.notifier).sincronizar();
  if (!context.mounted || r == null) return;
  if (!r.ok && !silencioso) aviso(context, 'No se pudo sincronizar: ${r.error}', error: true);
  if (r.ok && !silencioso) aviso(context, r.subidos > 0 ? 'Sincronizado: ${r.subidos} registros subidos' : 'Ruta actualizada');
  if (r.rechazados > 0) aviso(context, '${r.rechazados} registros fueron rechazados por el servidor. Revise el resumen del día.', error: true);
}

/// Bloquea la pantalla mientras se guarda, para que un segundo toque no duplique el registro.
Future<T> conEspera<T>(BuildContext context, String texto, Future<T> Function() tarea) async {
  final navegador = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3)),
          const SizedBox(width: 20),
          Expanded(child: Text(texto)),
        ]),
      ),
    ),
  );
  try {
    return await tarea();
  } finally {
    navegador.pop();
  }
}

class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, this.color, this.icono});
  final String texto;
  final Color? color;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icono != null) ...[Icon(icono, size: 14, color: c), const SizedBox(width: 4)],
        Text(texto, style: Theme.of(context).textTheme.labelMedium!.merge(TextStyle(color: c, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

/// Estado vacío o de error que explica qué pasa y qué hacer.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({super.key, required this.icono, required this.titulo, this.texto, this.accion});
  final IconData icono;
  final String titulo;
  final String? texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icono, size: 48, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(titulo, style: tema.textTheme.titleMedium, textAlign: TextAlign.center),
          if (texto != null) ...[
            const SizedBox(height: 8),
            Text(texto!, style: tema.textTheme.bodyMedium!.copyWith(color: tema.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
          ],
          if (accion != null) ...[const SizedBox(height: 24), accion!],
        ]),
      ),
    );
  }
}
