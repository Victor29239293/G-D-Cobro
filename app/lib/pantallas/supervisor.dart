import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../datos/api.dart';
import '../dominio/problemas.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'comun.dart';
import 'problemas.dart';
import 'tema.dart';

typedef Json = Map<String, dynamic>;

/// Llama a la API del supervisor; si la sesión venció, vuelve a pedir la clave.
Future<T> _conSesion<T>(Ref ref, Future<T> Function(ApiCobro api) fn) async {
  final api = ref.watch(apiProvider);
  if (api == null) throw ErrorConexion('Sin sesión');
  try {
    return await fn(api);
  } on ErrorConexion catch (e) {
    if (e.sesionVencida) await ref.read(sesionProvider.notifier).pedirClave();
    rethrow;
  }
}

final _problemasProvider = FutureProvider.autoDispose.family<List<Json>, String>(
  (ref, estado) => _conSesion(ref, (api) async => (await api.problemas(estado: estado)).cast<Json>()),
);

final _problemaProvider = FutureProvider.autoDispose.family<Json, String>(
  (ref, id) => _conSesion(ref, (api) => api.problema(id)),
);

String _nombreCliente(Json p) => '${p['cliente']['apellidos']} ${p['cliente']['nombres']}';
String _lugar(Json p) => '${p['cliente']['sector']['ruta']['nombre']} · ${p['cliente']['sector']['nombre']}';
double? _numero(Object? v) => v == null ? null : double.tryParse('$v');

String _haceCuanto(DateTime fecha) {
  final d = DateTime.now().difference(fecha);
  if (d.inMinutes < 1) return 'hace un momento';
  if (d.inHours < 1) return 'hace ${d.inMinutes} min';
  if (d.inDays < 1) return 'hace ${d.inHours} h';
  if (d.inDays == 1) return 'ayer';
  if (d.inDays < 7) return 'hace ${d.inDays} días';
  return horaEcuador(fecha);
}

/// Bandeja del supervisor: problemas reportados por los cobradores, por estado.
class SupervisorPantalla extends ConsumerWidget {
  const SupervisorPantalla({super.key});

  Future<void> _salir(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (ok == true) await ref.read(sesionProvider.notifier).salir();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final nombre = ref.watch(sesionProvider).value?.nombre ?? '';
    String etiqueta(String estado) {
      final n = ref.watch(_problemasProvider(estado)).value?.length;
      return n == null || estado == 'RESUELTO' ? textoEstadoProblema(estado) : '${textoEstadoProblema(estado)} ($n)';
    }

    return DefaultTabController(
      length: estadosProblema.length,
      child: Scaffold(
        appBar: AppBar(
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Problemas en la ruta'),
            Text('Supervisor · $nombre', style: tema.textTheme.bodySmall!.copyWith(color: tema.colorScheme.onSurfaceVariant)),
          ]),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Más opciones',
              onSelected: (v) {
                if (v == 'salir') _salir(context, ref);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'salir', child: ListTile(leading: Icon(Icons.logout), title: Text('Cerrar sesión'), contentPadding: EdgeInsets.zero)),
              ],
            ),
          ],
          bottom: TabBar(tabs: [for (final e in estadosProblema) Tab(text: etiqueta(e))]),
        ),
        body: TabBarView(children: [for (final e in estadosProblema) _ListaProblemas(estado: e)]),
      ),
    );
  }
}

class _ListaProblemas extends ConsumerWidget {
  const _ListaProblemas({required this.estado});
  final String estado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(_problemasProvider(estado));
    Future<void> recargar() => ref.refresh(_problemasProvider(estado).future);

    return RefreshIndicator(
      onRefresh: recargar,
      child: lista.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ListView(children: [
          EstadoVacio(
            icono: Icons.cloud_off_outlined,
            titulo: 'No se pudieron cargar los problemas',
            texto: mensajeError(e),
            accion: OutlinedButton(onPressed: recargar, child: const Text('Reintentar')),
          ),
        ]),
        data: (items) => items.isEmpty
            ? ListView(children: [
                EstadoVacio(
                  icono: Icons.task_alt,
                  titulo: switch (estado) {
                    'ABIERTO' => 'No hay problemas nuevos',
                    'EN_PROCESO' => 'Nada en camino',
                    _ => 'Aún no hay problemas resueltos',
                  },
                ),
              ])
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) => _TarjetaProblema(problema: items[i]),
              ),
      ),
    );
  }
}

class _TarjetaProblema extends ConsumerWidget {
  const _TarjetaProblema({required this.problema});
  final Json problema;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = problema;
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final color = colorEstadoProblema(context, p['estado'] as String);
    final fecha = DateTime.parse(p['fechaHora'] as String);
    final credito = p['credito'] as Json?;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => ProblemaPantalla(id: p['id'] as String)));
          for (final e in estadosProblema) {
            ref.invalidate(_problemasProvider(e));
          }
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(iconoTipoProblema(p['tipo'] as String), color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(textoTipoProblema(p['tipo'] as String), style: tema.textTheme.labelLarge!.copyWith(color: color))),
                  Text(_haceCuanto(fecha), style: tema.textTheme.labelSmall!.copyWith(color: colores.onSurfaceVariant)),
                ]),
                const SizedBox(height: 2),
                Text(_nombreCliente(p), style: tema.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  [_lugar(p), if (credito != null) 'N.º ${credito['numero']}'].join(' · '),
                  style: tema.textTheme.bodySmall!.copyWith(color: colores.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(p['descripcion'] as String, maxLines: 2, overflow: TextOverflow.ellipsis, style: tema.textTheme.bodyMedium),
                const SizedBox(height: 6),
                Text(
                  'Reportó ${p['cobrador']['usuario']['nombre']}',
                  style: tema.textTheme.labelSmall!.copyWith(color: colores.onSurfaceVariant),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Detalle para atender el problema: cómo llegar, contacto y estado del crédito.
class ProblemaPantalla extends ConsumerWidget {
  const ProblemaPantalla({super.key, required this.id});
  final String id;

  Future<void> _cambiar(BuildContext context, WidgetRef ref, String estado, {String? resolucion}) async {
    try {
      await conEspera(context, 'Guardando…', () => ref.read(apiProvider)!.cambiarEstadoProblema(id, estado, resolucion: resolucion));
    } catch (e) {
      if (context.mounted) aviso(context, mensajeError(e), error: true);
      return;
    }
    ref.invalidate(_problemaProvider(id));
    if (context.mounted) {
      aviso(context, switch (estado) {
        'EN_PROCESO' => 'Marcado: va en camino',
        'RESUELTO' => 'Problema resuelto',
        _ => 'Problema reabierto',
      });
    }
  }

  Future<void> _resolver(BuildContext context, WidgetRef ref) async {
    final resolucion = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _FormResolucion(),
    );
    if (resolucion != null && context.mounted) await _cambiar(context, ref, 'RESUELTO', resolucion: resolucion);
  }

  /// Con GPS del cliente va directo; si no, al lugar del reporte; si tampoco, busca la dirección.
  Future<void> _comoLlegar(Json p) {
    final c = p['cliente'] as Json;
    final lat = _numero(c['latitud']) ?? _numero(p['latitud']);
    final lng = _numero(c['longitud']) ?? _numero(p['longitud']);
    final destino = lat != null && lng != null ? '$lat,$lng' : '${c['direccion']}, ${c['sector']['nombre']}, Ecuador';
    return launchUrl(
      Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destino}),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datos = ref.watch(_problemaProvider(id));
    return Scaffold(
      appBar: AppBar(title: const Text('Problema reportado')),
      body: datos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EstadoVacio(
          icono: Icons.cloud_off_outlined,
          titulo: 'No se pudo abrir el problema',
          texto: mensajeError(e),
          accion: OutlinedButton(onPressed: () => ref.invalidate(_problemaProvider(id)), child: const Text('Reintentar')),
        ),
        data: (p) => _detalle(context, ref, p),
      ),
      bottomNavigationBar: datos.value == null ? null : _acciones(context, ref, datos.value!['estado'] as String),
    );
  }

  Widget _acciones(BuildContext context, WidgetRef ref, String estado) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(children: [
            if (estado == 'ABIERTO') ...[
              Expanded(
                flex: 2,
                child: OutlinedButton(onPressed: () => _cambiar(context, ref, 'EN_PROCESO'), child: const Text('Voy en camino')),
              ),
              const SizedBox(width: 12),
            ],
            if (estado != 'RESUELTO')
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: () => _resolver(context, ref),
                  icon: const Icon(Icons.task_alt),
                  label: const Text('Marcar resuelto'),
                ),
              )
            else
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _cambiar(context, ref, 'ABIERTO'),
                  icon: const Icon(Icons.undo),
                  label: const Text('Reabrir'),
                ),
              ),
          ]),
        ),
      );

  Widget _detalle(BuildContext context, WidgetRef ref, Json p) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final estilo = tema.textTheme;
    final estado = p['estado'] as String;
    final color = colorEstadoProblema(context, estado);
    final c = p['cliente'] as Json;
    final telefono = c['telefono'] as String?;
    final whatsapp = telefonoWhatsapp(telefono);
    final conGps = _numero(c['latitud']) != null;
    final lugarReporte = _numero(p['latitud']) != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(iconoTipoProblema(p['tipo'] as String), color: color),
                const SizedBox(width: 8),
                Expanded(child: Text(textoTipoProblema(p['tipo'] as String), style: estilo.titleLarge)),
                Etiqueta(textoEstadoProblema(estado), color: color),
              ]),
              const SizedBox(height: 12),
              Text(p['descripcion'] as String, style: estilo.bodyLarge),
              const SizedBox(height: 12),
              Text(
                'Reportó ${p['cobrador']['usuario']['nombre']} · ${horaEcuador(DateTime.parse(p['fechaHora'] as String))}',
                style: estilo.bodySmall!.copyWith(color: colores.onSurfaceVariant),
              ),
              if (p['atendidoPor'] != null)
                Text('Atiende ${p['atendidoPor']['nombre']}', style: estilo.bodySmall!.copyWith(color: colores.onSurfaceVariant)),
              if (p['resolucion'] != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: context.estado.exito.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)),
                  child: Text('Resolución: ${p['resolucion']}', style: estilo.bodyMedium),
                ),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () => _comoLlegar(p), icon: const Icon(Icons.directions), label: const Text('Cómo llegar')),
        const SizedBox(height: 4),
        Text(
          conGps
              ? 'Va a la ubicación registrada del cliente.'
              : lugarReporte
                  ? 'El cliente no tiene ubicación registrada: va al lugar donde el cobrador hizo el reporte.'
                  : 'Sin ubicación: se busca la dirección en el mapa.',
          textAlign: TextAlign.center,
          style: estilo.bodySmall!.copyWith(color: colores.onSurfaceVariant),
        ),
        if (telefono != null) ...[
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => launchUrl(Uri(scheme: 'tel', path: telefono.replaceAll(RegExp(r'[^\d+]'), ''))),
                icon: const Icon(Icons.phone_outlined),
                label: const Text('Llamar'),
              ),
            ),
            if (whatsapp != null) ...[
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse('https://wa.me/$whatsapp'), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('WhatsApp'),
                ),
              ),
            ],
          ]),
        ],
        _Titulo('Cliente'),
        Card(
          child: Column(children: [
            ListTile(leading: const Icon(Icons.person_outline), title: Text(_nombreCliente(p)), subtitle: Text('Cédula ${c['cedula']}')),
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(c['direccion'] as String),
              subtitle: Text([_lugar(p), if (c['referencia'] != null) c['referencia'] as String].join('\n')),
              isThreeLine: c['referencia'] != null,
            ),
            if (telefono != null) ListTile(leading: const Icon(Icons.phone_outlined), title: Text(telefono)),
          ]),
        ),
        if (p['credito'] != null) ...[
          _Titulo('Crédito'),
          _CreditoResumen(credito: p['credito'] as Json),
        ],
      ],
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
        child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
      );
}

/// Saldo, atraso y últimos pagos, para conversar con el cliente con datos a la mano.
class _CreditoResumen extends StatelessWidget {
  const _CreditoResumen({required this.credito});
  final Json credito;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final cuotas = [
      for (final q in (credito['cuotas'] as List).cast<Json>())
        CuotaEstado(
          id: q['id'] as String,
          numero: q['numero'] as int,
          vence: DateTime.parse(q['fechaVencimiento'] as String),
          valor: aCentavos(q['valor']),
          pagado: aCentavos(q['valorPagado']),
        ),
    ];
    final s = situacion(cuotas, hoyEcuador());
    final abonos = (credito['abonos'] as List).cast<Json>();
    final articulos = (credito['detalles'] as List)
        .cast<Json>()
        .map((d) => [d['articulo']['descripcion'], d['articulo']['marca'], d['articulo']['modelo']].whereType<String>().join(' '))
        .join(', ');

    Widget fila(String titulo, String valor, {Color? color, bool negrita = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(titulo, style: tema.textTheme.bodyMedium!.copyWith(color: colores.onSurfaceVariant))),
            Text(valor, style: tema.textTheme.bodyLarge!.merge(cifras).copyWith(color: color, fontWeight: negrita ? FontWeight.w700 : null)),
          ]),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('N.º ${credito['numero']} · ${credito['estado']}', style: tema.textTheme.titleSmall),
          if (articulos.isNotEmpty) Text(articulos, style: tema.textTheme.bodySmall!.copyWith(color: colores.onSurfaceVariant)),
          const SizedBox(height: 8),
          fila('Saldo', dinero(aCentavos(credito['saldo'])), negrita: true),
          fila('Atrasado', dinero(s.atrasado), color: s.atrasado > 0 ? colores.error : null),
          fila('Falta este mes', dinero(s.faltaMesActual)),
          const Divider(height: 24),
          Text('Últimos abonos', style: tema.textTheme.labelLarge),
          const SizedBox(height: 4),
          if (abonos.isEmpty)
            Text('Sin abonos registrados.', style: tema.textTheme.bodyMedium!.copyWith(color: colores.onSurfaceVariant))
          else
            for (final a in abonos.take(5)) fila(horaEcuador(DateTime.parse(a['fechaHora'] as String)), dinero(aCentavos(a['monto']))),
        ]),
      ),
    );
  }
}

class _FormResolucion extends StatefulWidget {
  const _FormResolucion();

  @override
  State<_FormResolucion> createState() => _FormResolucionState();
}

class _FormResolucionState extends State<_FormResolucion> {
  final _texto = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _guardar() {
    final t = _texto.text.trim();
    if (t.length < 3) return setState(() => _error = 'Escriba qué se hizo para resolverlo');
    Navigator.pop(context, t);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Marcar resuelto', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('El cobrador verá esta respuesta en su teléfono.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        TextField(
          controller: _texto,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: '¿Qué se hizo?',
            hintText: 'Ej.: nueva dirección Calle 12 y Av. 5; pagará los sábados',
            alignLabelWithHint: true,
            errorText: _error,
          ),
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _guardar, child: const Text('Guardar resolución')),
      ]),
    );
  }
}
