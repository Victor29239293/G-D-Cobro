import 'package:dio/dio.dart';

class ErrorConexion implements Exception {
  ErrorConexion(this.mensaje, {this.sesionVencida = false});
  final String mensaje;
  final bool sesionVencida;
  @override
  String toString() => mensaje;
}

/// Cliente de la API de G&D Cobro.
class ApiCobro {
  ApiCobro({required String servidor, String? token})
      : _dio = Dio(BaseOptions(
          baseUrl: '${servidor.replaceAll(RegExp(r'/+$'), '')}/api',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
          headers: {'Authorization': ?(token == null ? null : 'Bearer $token')},
        ));

  final Dio _dio;

  Future<T> _llamar<T>(Future<Response<dynamic>> Function() fn) async {
    try {
      return (await fn()).data as T;
    } on DioException catch (e) {
      final codigo = e.response?.statusCode;
      final datos = e.response?.data;
      final mensaje = datos is Map ? (datos['message'] is List ? (datos['message'] as List).join('. ') : '${datos['message']}') : null;
      if (codigo == 401) throw ErrorConexion(mensaje ?? 'Sesión vencida', sesionVencida: true);
      if (codigo != null) throw ErrorConexion(mensaje ?? 'Error del servidor ($codigo)');
      throw ErrorConexion('Sin conexión con el servidor');
    }
  }

  Future<Map<String, dynamic>> login(String usuario, String clave) =>
      _llamar(() => _dio.post('/auth/login', data: {'usuario': usuario, 'clave': clave}));

  Future<Map<String, dynamic>> bajada({String? desde}) =>
      _llamar(() => _dio.get('/sync/bajada', queryParameters: {'desde': ?desde}));

  Future<Map<String, dynamic>> subida(Map<String, dynamic> paquete) => _llamar(() => _dio.post('/sync/subida', data: paquete));

  // ---------------- Supervisor ----------------

  Future<List<dynamic>> problemas({String? estado}) => _llamar(() => _dio.get('/problemas', queryParameters: {'estado': ?estado}));

  Future<Map<String, dynamic>> problema(String id) => _llamar(() => _dio.get('/problemas/$id'));

  Future<Map<String, dynamic>> cambiarEstadoProblema(String id, String estado, {String? resolucion}) =>
      _llamar(() => _dio.patch('/problemas/$id/estado', data: {'estado': estado, 'resolucion': ?resolucion}));
}
