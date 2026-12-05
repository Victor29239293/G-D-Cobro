import 'api.dart';
import 'repositorio.dart';

class ResultadoSync {
  const ResultadoSync({this.subidos = 0, this.rechazados = 0, this.error, this.sesionVencida = false});
  final int subidos;
  final int rechazados;
  final String? error;
  final bool sesionVencida;
  bool get ok => error == null;
}

/// Primero sube lo pendiente (idempotente por UUID) y luego baja los cambios de la ruta.
class Sincronizador {
  Sincronizador(this.repo, this.api);
  final Repositorio repo;
  final ApiCobro api;
  bool _enCurso = false;

  Future<ResultadoSync> sincronizar({bool completa = false}) async {
    if (_enCurso) return const ResultadoSync();
    _enCurso = true;
    try {
      var subidos = 0;
      var rechazados = 0;
      final paquete = await repo.paqueteSubida();
      if ((paquete['abonos'] as List).isNotEmpty || (paquete['visitas'] as List).isNotEmpty) {
        final r = await repo.aplicarRespuestaSubida(await api.subida(paquete));
        subidos = r.aplicados;
        rechazados = r.rechazados;
      }
      final desde = completa ? null : await repo.db.ajuste('ultimaBajada');
      await repo.guardarBajada(await api.bajada(desde: desde), completa: desde == null);
      return ResultadoSync(subidos: subidos, rechazados: rechazados);
    } on ErrorConexion catch (e) {
      return ResultadoSync(error: e.mensaje, sesionVencida: e.sesionVencida);
    } finally {
      _enCurso = false;
    }
  }
}
