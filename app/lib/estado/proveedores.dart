import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../datos/api.dart';
import '../datos/base_local.dart';
import '../datos/repositorio.dart';
import '../datos/sincronizacion.dart';

/// Servidor de producción. Para probar con la API local:
/// flutter run --dart-define=API_URL=http://10.0.2.2:3000
const servidorPorDefecto = String.fromEnvironment('API_URL', defaultValue: 'https://g-d-cobro-production.up.railway.app');

/// En la versión publicada el cobrador no ve ni cambia la dirección del servidor.
const servidorFijo = kReleaseMode;

/// Roles que pueden usar la app: el cobrador en la ruta y el administrador como supervisor.
const rolCobrador = 'COBRADOR';
const rolSupervisor = 'ADMINISTRADOR';

class Sesion {
  const Sesion({required this.servidor, required this.token, required this.nombre, required this.usuario, this.rol = rolCobrador});
  final String servidor;
  final String token;
  final String nombre;
  final String usuario;
  final String rol;

  bool get esSupervisor => rol == rolSupervisor;

  Map<String, dynamic> toJson() => {'servidor': servidor, 'token': token, 'nombre': nombre, 'usuario': usuario, 'rol': rol};
  // Las sesiones guardadas antes de existir el rol eran todas de cobrador.
  factory Sesion.fromJson(Map<String, dynamic> j) => Sesion(
        servidor: j['servidor'] as String,
        token: j['token'] as String,
        nombre: j['nombre'] as String,
        usuario: j['usuario'] as String,
        rol: j['rol'] as String? ?? rolCobrador,
      );
}

final almacenSeguroProvider = Provider((_) => const FlutterSecureStorage());

/// Base local cifrada; la clave se genera una vez y se guarda en el almacén seguro.
final baseLocalProvider = FutureProvider<BaseLocal>((ref) async {
  final almacen = ref.watch(almacenSeguroProvider);
  var clave = await almacen.read(key: 'claveBase');
  if (clave == null) {
    final r = Random.secure();
    clave = base64Url.encode(List<int>.generate(32, (_) => r.nextInt(256)));
    await almacen.write(key: 'claveBase', value: clave);
  }
  final db = await BaseLocal.abrir(clave);
  ref.onDispose(db.close);
  return db;
});

final repositorioProvider = FutureProvider<Repositorio>((ref) async => Repositorio(await ref.watch(baseLocalProvider.future)));

class SesionNotifier extends AsyncNotifier<Sesion?> {
  @override
  Future<Sesion?> build() async {
    final guardada = await ref.read(almacenSeguroProvider).read(key: 'sesion');
    return guardada == null ? null : Sesion.fromJson(jsonDecode(guardada) as Map<String, dynamic>);
  }

  Future<void> entrar(String servidor, String usuario, String clave) async {
    // En la versión publicada la clave y los datos de clientes solo viajan cifrados.
    if (kReleaseMode && !servidor.startsWith('https://')) {
      throw ErrorConexion('La dirección del servidor debe empezar con https://');
    }
    final r = await ApiCobro(servidor: servidor).login(usuario, clave);
    final u = r['usuario'] as Map<String, dynamic>;
    final rol = u['rol'] as String;
    if (rol != rolCobrador && rol != rolSupervisor) throw ErrorConexion('Esta app es para cobradores y el administrador');
    final anterior = state.value;
    final sesion = Sesion(servidor: servidor, token: r['accessToken'] as String, nombre: u['nombre'] as String, usuario: usuario, rol: rol);
    // Si entra otro cobrador en el mismo teléfono, se descarta la cartera anterior.
    if (anterior != null && anterior.usuario != usuario) {
      await (await ref.read(baseLocalProvider.future)).vaciar();
    }
    await ref.read(almacenSeguroProvider).write(key: 'sesion', value: jsonEncode(sesion.toJson()));
    await ref.read(almacenSeguroProvider).write(key: 'ultimoServidor', value: servidor);
    state = AsyncData(sesion);
  }

  /// Cierra la sesión. Los datos locales se borran solo si no hay nada pendiente.
  Future<void> salir() async {
    final db = await ref.read(baseLocalProvider.future);
    await db.vaciar();
    await ref.read(almacenSeguroProvider).delete(key: 'sesion');
    state = const AsyncData(null);
  }

  /// Token vencido: se pide la clave otra vez, sin borrar lo pendiente.
  Future<void> pedirClave() async {
    final actual = state.value;
    if (actual == null) return;
    await ref.read(almacenSeguroProvider).delete(key: 'sesion');
    state = const AsyncData(null);
  }
}

final sesionProvider = AsyncNotifierProvider<SesionNotifier, Sesion?>(SesionNotifier.new);

final ultimoServidorProvider = FutureProvider<String>((ref) async =>
    servidorFijo ? servidorPorDefecto : await ref.watch(almacenSeguroProvider).read(key: 'ultimoServidor') ?? servidorPorDefecto);

final sincronizadorProvider = FutureProvider<Sincronizador?>((ref) async {
  final sesion = ref.watch(sesionProvider).value;
  // El supervisor trabaja en línea: no tiene ruta que bajar.
  if (sesion == null || sesion.esSupervisor) return null;
  return Sincronizador(await ref.watch(repositorioProvider.future), ApiCobro(servidor: sesion.servidor, token: sesion.token));
});

/// API con la sesión actual, para las pantallas que trabajan en línea (supervisor).
final apiProvider = Provider<ApiCobro?>((ref) {
  final sesion = ref.watch(sesionProvider).value;
  return sesion == null ? null : ApiCobro(servidor: sesion.servidor, token: sesion.token);
});

final carteraProvider = StreamProvider<List<CreditoVista>>((ref) async* {
  final repo = await ref.watch(repositorioProvider.future);
  yield* repo.observarCartera();
});

final pendientesProvider = StreamProvider<int>((ref) async* {
  final repo = await ref.watch(repositorioProvider.future);
  yield* repo.observarCantidadPendientes();
});

class InfoRuta {
  const InfoRuta({required this.nombre, required this.diasCobro, required this.diasRepaso, this.ultimaBajada});
  final String nombre;
  final List<int> diasCobro;
  final List<int> diasRepaso;
  final DateTime? ultimaBajada;
}

final rutaProvider = StreamProvider<InfoRuta>((ref) async* {
  final db = await ref.watch(baseLocalProvider.future);
  List<int> dias(String? t) => (t ?? '').split(',').where((x) => x.isNotEmpty).map(int.parse).toList();
  yield* db.select(db.ajustes).watch().map((filas) {
    final m = {for (final f in filas) f.clave: f.valor};
    return InfoRuta(
      nombre: m['rutaNombre'] ?? 'Mi ruta',
      diasCobro: dias(m['diasCobro']),
      diasRepaso: dias(m['diasRepaso']),
      ultimaBajada: m['ultimaBajada'] == null ? null : DateTime.parse(m['ultimaBajada']!),
    );
  });
});

/// Estado visible de la sincronización (para el botón y los avisos).
class EstadoSincronizacion {
  const EstadoSincronizacion({this.enCurso = false, this.ultimo});
  final bool enCurso;
  final ResultadoSync? ultimo;
}

class SincronizacionNotifier extends Notifier<EstadoSincronizacion> {
  Timer? _timer;

  @override
  EstadoSincronizacion build() {
    // Reintenta cada 2 minutos mientras la app está abierta.
    _timer = Timer.periodic(const Duration(minutes: 2), (_) => sincronizar());
    ref.onDispose(() => _timer?.cancel());
    return const EstadoSincronizacion();
  }

  Future<ResultadoSync?> sincronizar({bool completa = false}) async {
    final s = await ref.read(sincronizadorProvider.future);
    if (s == null || state.enCurso) return null;
    state = EstadoSincronizacion(enCurso: true, ultimo: state.ultimo);
    final r = await s.sincronizar(completa: completa);
    state = EstadoSincronizacion(ultimo: r);
    if (r.sesionVencida) await ref.read(sesionProvider.notifier).pedirClave();
    return r;
  }
}

final sincronizacionProvider = NotifierProvider<SincronizacionNotifier, EstadoSincronizacion>(SincronizacionNotifier.new);
