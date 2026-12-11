import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/lista_del_dia.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'cartilla.dart';
import 'comun.dart';
import 'resumen.dart';
import 'tema.dart';

class InicioPantalla extends ConsumerStatefulWidget {
  const InicioPantalla({super.key});

  @override
  ConsumerState<InicioPantalla> createState() => _InicioPantallaState();
}

class _InicioPantallaState extends ConsumerState<InicioPantalla> with WidgetsBindingObserver {
  final _buscador = TextEditingController();
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sincronizar(silencioso: true));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _buscador.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _sincronizar(silencioso: true);
  }

  Future<void> _sincronizar({bool silencioso = false}) async {
    final r = await ref.read(sincronizacionProvider.notifier).sincronizar();
    if (!mounted || r == null) return;
    if (!r.ok && !silencioso) aviso(context, 'No se pudo sincronizar: ${r.error}', error: true);
    if (r.ok && !silencioso) aviso(context, r.subidos > 0 ? 'Sincronizado: ${r.subidos} registros subidos' : 'Ruta actualizada');
    if (r.rechazados > 0) aviso(context, '${r.rechazados} registros fueron rechazados por el servidor. Revise el resumen del día.', error: true);
  }

  void _limpiarBusqueda() {
    _buscador.clear();
    setState(() => _busqueda = '');
  }

  void _abrirResumen() => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumenPantalla()));

  Future<void> _salir() async {
    final pendientes = ref.read(pendientesProvider).value ?? 0;
    if (pendientes > 0) {
      aviso(context, 'Hay $pendientes registros sin subir. Sincronice antes de salir.', error: true);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Se borrarán los datos de la ruta de este teléfono. Para volver a cobrar tendrá que entrar con señal.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (ok == true) await ref.read(sesionProvider.notifier).salir();
  }

  @override
  Widget build(BuildContext context) {
    final cartera = ref.watch(carteraProvider);
    final ruta = ref.watch(rutaProvider).value;
    final pendientes = ref.watch(pendientesProvider).value ?? 0;
    final sync = ref.watch(sincronizacionProvider);
    final hoy = hoyEcuador();
    final tipo = ruta == null ? TipoDia.libre : tipoDia(hoy, ruta.diasCobro, ruta.diasRepaso);
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ruta?.nombre ?? 'Mi ruta'),
            Text(
              switch (tipo) {
                TipoDia.cobro => 'Día de cobro',
                TipoDia.repaso => 'Día de repaso: solo quienes no pagaron',
                TipoDia.libre => 'Día sin cobro programado',
              },
              style: tema.textTheme.bodySmall!.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(tooltip: 'Resumen del día', onPressed: _abrirResumen, icon: const Icon(Icons.receipt_long_outlined)),
          IconButton(
            tooltip: pendientes > 0 ? 'Sincronizar ($pendientes sin subir)' : 'Sincronizar',
            onPressed: sync.enCurso ? null : () => _sincronizar(),
            icon: sync.enCurso
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Badge(isLabelVisible: pendientes > 0, label: Text('$pendientes'), child: const Icon(Icons.sync)),
          ),
          PopupMenuButton<String>(
            tooltip: 'Más opciones',
            onSelected: (v) {
              if (v == 'salir') _salir();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'salir', child: ListTile(leading: Icon(Icons.logout), title: Text('Cerrar sesión'), contentPadding: EdgeInsets.zero)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (sync.ultimo?.ok == false)
            MaterialBanner(
              leading: Icon(Icons.cloud_off_outlined, color: tema.colorScheme.onSurfaceVariant),
              content: Text('Sin conexión. Los cobros se guardan en el teléfono y se suben solos al volver la señal.'
                  '${ruta?.ultimaBajada != null ? ' Ruta actualizada el ${horaEcuador(ruta!.ultimaBajada!)}.' : ''}'),
              actions: [TextButton(onPressed: sync.enCurso ? null : () => _sincronizar(), child: const Text('Reintentar'))],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _buscador,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Nombre, cédula o N.º de crédito',
                filled: true,
                fillColor: tema.colorScheme.surfaceContainerHigh,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
                suffixIcon: _busqueda.isEmpty ? null : IconButton(tooltip: 'Limpiar búsqueda', icon: const Icon(Icons.close), onPressed: _limpiarBusqueda),
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
          ),
          Expanded(
            child: cartera.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => EstadoVacio(icono: Icons.error_outline, titulo: 'No se pudo abrir la ruta guardada', texto: mensajeError(e)),
              data: (lista) {
                final items = listaDelDia(
                  cartera: lista,
                  hoy: hoy,
                  diasCobro: ruta?.diasCobro ?? const [],
                  diasRepaso: ruta?.diasRepaso ?? const [],
                  busqueda: _busqueda,
                );
                if (items.isEmpty) return _vacio(lista.isEmpty, tipo, sync.enCurso);
                final porCobrar = items.where((i) => !i.pagoHoy && !i.situacion.alDia).length;
                final pagaron = items.where((i) => i.pagoHoy).length;
                return RefreshIndicator(
                  onRefresh: () => _sincronizar(),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: items.length + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                          child: Text(
                            _busqueda.isEmpty
                                ? '$porCobrar por cobrar · $pagaron pagaron hoy · ${items.length} en total'
                                : '${items.length} ${items.length == 1 ? 'resultado' : 'resultados'}',
                            style: tema.textTheme.labelLarge!.copyWith(color: tema.colorScheme.onSurfaceVariant),
                          ),
                        );
                      }
                      final item = items[i - 1];
                      final anterior = i > 1 ? items[i - 2] : null;
                      final sector = item.vista.sector?.nombre ?? 'Sin sector';
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (anterior == null || anterior.vista.sector?.id != item.vista.sector?.id)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                              child: Text(sector, style: tema.textTheme.titleSmall!.copyWith(color: tema.colorScheme.primary)),
                            ),
                          _TarjetaCliente(item: item),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _vacio(bool sinDatos, TipoDia tipo, bool sincronizando) {
    if (sinDatos) {
      return EstadoVacio(
        icono: Icons.cloud_download_outlined,
        titulo: 'Aún no hay clientes en este teléfono',
        texto: 'Conéctese a internet y sincronice para descargar su ruta.',
        accion: FilledButton.icon(
          onPressed: sincronizando ? null : () => _sincronizar(),
          icon: const Icon(Icons.sync),
          label: const Text('Sincronizar ahora'),
        ),
      );
    }
    if (_busqueda.isNotEmpty) {
      return EstadoVacio(
        icono: Icons.search_off,
        titulo: 'Ningún cliente coincide con «$_busqueda»',
        texto: 'Busque por apellido, nombre, cédula o número de crédito.',
        accion: OutlinedButton(onPressed: _limpiarBusqueda, child: const Text('Limpiar búsqueda')),
      );
    }
    return EstadoVacio(
      icono: Icons.task_alt,
      titulo: tipo == TipoDia.repaso ? 'No queda nadie por repasar' : 'Nadie pendiente en la lista',
      texto: tipo == TipoDia.repaso ? 'Todos los clientes pagaron desde el último día de cobro.' : null,
    );
  }
}

class _TarjetaCliente extends StatelessWidget {
  const _TarjetaCliente({required this.item});
  final ItemDelDia item;

  @override
  Widget build(BuildContext context) {
    final v = item.vista;
    final s = item.situacion;
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final estado = context.estado;
    final hoy = hoyEcuador();
    final inicioHoy = DateTime.utc(hoy.year, hoy.month, hoy.day, 5);
    // Lo que el cobrador necesita de un vistazo: a quién, dónde, cuánto cobrar o cuánto ya pagó.
    final monto = item.pagoHoy
        ? v.abonosVigentes.where((a) => !a.fechaHora.toUtc().isBefore(inicioHoy)).fold(0, (t, a) => t + a.monto)
        : (v.porVisita < v.credito.saldo ? v.porVisita : v.credito.saldo);
    final montoColor = item.pagoHoy ? estado.exito : colores.onSurface;
    final montoTexto = item.pagoHoy ? 'pagó hoy' : textoFrecuencia(v.frecuencia).toLowerCase();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CartillaPantalla(creditoId: v.credito.id))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${v.cliente.apellidos} ${v.cliente.nombres}', style: tema.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    'N.º ${v.credito.numero} · ${v.cliente.direccion}',
                    style: tema.textTheme.bodyMedium!.copyWith(color: colores.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    if (s.atrasado > 0) Etiqueta('Atrasado ${dinero(s.atrasado)}', color: colores.error, icono: Icons.warning_amber_rounded),
                    if (!item.pagoHoy && s.faltaMesActual > 0) Etiqueta('Falta del mes ${dinero(s.faltaMesActual)}', color: estado.aviso),
                    if (s.alDia && !item.pagoHoy) Etiqueta('Al día', color: estado.exito),
                  ]),
                ]),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(dinero(monto), style: tema.textTheme.titleLarge!.merge(cifras).copyWith(color: montoColor, fontWeight: FontWeight.w700)),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (item.pagoHoy) ...[Icon(Icons.check, size: 14, color: estado.exito), const SizedBox(width: 2)],
                  Text(montoTexto, style: tema.textTheme.labelMedium!.copyWith(color: item.pagoHoy ? estado.exito : colores.onSurfaceVariant)),
                ]),
                const SizedBox(height: 6),
                Text('saldo ${dinero(v.credito.saldo)}', style: tema.textTheme.bodySmall!.merge(cifras).copyWith(color: colores.onSurfaceVariant)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
