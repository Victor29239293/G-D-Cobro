import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/lista_del_dia.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'comun.dart';
import 'resumen.dart';
import 'sector.dart';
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

  Future<void> _sincronizar({bool silencioso = false}) => sincronizarConAviso(context, ref, silencioso: silencioso);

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
                return RefreshIndicator(
                  onRefresh: () => _sincronizar(),
                  child: _busqueda.isEmpty ? _sectores(items) : _resultados(items),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Sin búsqueda: el avance del día y un acceso por sector.
  Widget _sectores(List<ItemDelDia> items) {
    final sectores = resumenPorSector(items);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _ResumenDia(items: items),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text('Sectores', style: Theme.of(context).textTheme.titleSmall!.copyWith(color: Theme.of(context).colorScheme.primary)),
        ),
        for (final s in sectores) ...[_TarjetaSector(resumen: s), const SizedBox(height: 8)],
      ],
    );
  }

  /// Con búsqueda: resultados de toda la ruta, indicando el sector de cada uno.
  Widget _resultados(List<ItemDelDia> items) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) => i == 0
          ? Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                '${items.length} ${items.length == 1 ? 'resultado' : 'resultados'}',
                style: Theme.of(context).textTheme.labelLarge!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            )
          : TarjetaCliente(item: items[i - 1], mostrarSector: true),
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

/// Cuánto se cobró hoy y cuántos de los que debían ya pagaron.
class _ResumenDia extends StatelessWidget {
  const _ResumenDia({required this.items});
  final List<ItemDelDia> items;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final cobrado = items.fold(0, (t, i) => t + i.cobradoHoy);
    final pagaron = items.where((i) => i.pagoHoy).length;
    final porCobrar = items.where((i) => i.porCobrar).length;
    final meta = pagaron + porCobrar;

    return Card(
      color: colores.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Cobrado hoy', style: tema.textTheme.labelLarge!.copyWith(color: colores.onPrimaryContainer)),
          Text(dinero(cobrado), style: tema.textTheme.headlineMedium!.merge(cifras).copyWith(color: colores.onPrimaryContainer, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: meta == 0 ? 1 : pagaron / meta,
              minHeight: 8,
              color: colores.primary,
              backgroundColor: colores.onPrimaryContainer.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            porCobrar == 0 ? 'Ruta completa: no queda nadie por cobrar' : '$pagaron de $meta pagaron · faltan $porCobrar',
            style: tema.textTheme.bodyMedium!.copyWith(color: colores.onPrimaryContainer),
          ),
        ]),
      ),
    );
  }
}

class _TarjetaSector extends StatelessWidget {
  const _TarjetaSector({required this.resumen});
  final ResumenSector resumen;

  @override
  Widget build(BuildContext context) {
    final r = resumen;
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final estado = context.estado;
    final meta = r.pagaron + r.porCobrar;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SectorPantalla(sectorId: r.id, nombre: r.nombre))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 8, 14),
          child: Row(children: [
            // Lo que falta en el sector, o un visto si ya terminó.
            CircleAvatar(
              radius: 22,
              backgroundColor: r.terminado ? estado.exito.withValues(alpha: 0.14) : colores.secondaryContainer,
              child: r.terminado
                  ? Icon(Icons.check_rounded, color: estado.exito)
                  : Text('${r.porCobrar}', style: tema.textTheme.titleMedium!.merge(cifras).copyWith(color: colores.onSecondaryContainer, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.nombre, style: tema.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  [
                    r.terminado ? 'Completo' : '${r.porCobrar} por cobrar',
                    '${r.pagaron} pagaron',
                    '${r.total} clientes',
                  ].join(' · '),
                  style: tema.textTheme.bodySmall!.copyWith(color: colores.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: meta == 0 ? 1 : r.pagaron / meta,
                    minHeight: 5,
                    color: r.terminado ? estado.exito : colores.primary,
                    backgroundColor: colores.surfaceContainerHighest,
                  ),
                ),
                if (r.atrasados > 0) ...[
                  const SizedBox(height: 8),
                  Etiqueta('${r.atrasados} con atraso', color: colores.error, icono: Icons.warning_amber_rounded),
                ],
              ]),
            ),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              if (r.cobradoHoy > 0)
                Text(dinero(r.cobradoHoy), style: tema.textTheme.titleSmall!.merge(cifras).copyWith(color: estado.exito, fontWeight: FontWeight.w700)),
              Icon(Icons.chevron_right, color: colores.onSurfaceVariant),
            ]),
          ]),
        ),
      ),
    );
  }
}
