import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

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

void aviso(BuildContext context, String texto, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(texto),
    backgroundColor: error ? Theme.of(context).colorScheme.error : null,
  ));
}

class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, this.color});
  final String texto;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
      child: Text(texto, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
