import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/lista_del_dia.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'cartilla.dart';
import 'comun.dart';
import 'tema.dart';

enum _Filtro { porCobrar, pagaron, todos }

/// Clientes de un sector. Abre en "Por cobrar" para que el cobrador vea solo a quién le falta visitar.
class SectorPantalla extends ConsumerStatefulWidget {
  const SectorPantalla({super.key, required this.sectorId, required this.nombre});
  final String sectorId;
  final String nombre;

  @override
  ConsumerState<SectorPantalla> createState() => _SectorPantallaState();
}

class _SectorPantallaState extends ConsumerState<SectorPantalla> {
  final _buscador = TextEditingController();
  String _busqueda = '';
  _Filtro? _filtro;

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  void _limpiarBusqueda() {
    _buscador.clear();
    setState(() => _busqueda = '');
  }

  @override
  Widget build(BuildContext context) {
    final cartera = ref.watch(carteraProvider);
    final ruta = ref.watch(rutaProvider).value;
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.nombre)),
      body: cartera.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EstadoVacio(icono: Icons.error_outline, titulo: 'No se pudo abrir la ruta guardada', texto: mensajeError(e)),
        data: (lista) {
          final todos = listaDelDia(
            cartera: lista,
            hoy: hoyEcuador(),
            diasCobro: ruta?.diasCobro ?? const [],
            diasRepaso: ruta?.diasRepaso ?? const [],
            busqueda: _busqueda,
          ).where((i) => i.sectorId == widget.sectorId).toList();
          final porCobrar = todos.where((i) => i.porCobrar).toList();
          final pagaron = todos.where((i) => i.pagoHoy).toList();
          // Si no queda nadie por cobrar, se abre directamente en "Todos".
          final filtro = _filtro ?? (porCobrar.isEmpty ? _Filtro.todos : _Filtro.porCobrar);
          final items = switch (filtro) {
            _Filtro.porCobrar => porCobrar,
            _Filtro.pagaron => pagaron,
            _Filtro.todos => todos,
          };

          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _buscador,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Buscar en ${widget.nombre}',
                  filled: true,
                  fillColor: tema.colorScheme.surfaceContainerHigh,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
                  suffixIcon: _busqueda.isEmpty ? null : IconButton(tooltip: 'Limpiar búsqueda', icon: const Icon(Icons.close), onPressed: _limpiarBusqueda),
                ),
                onChanged: (v) => setState(() => _busqueda = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<_Filtro>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: _Filtro.porCobrar, label: Text('Por cobrar ${porCobrar.length}')),
                    ButtonSegment(value: _Filtro.pagaron, label: Text('Pagaron ${pagaron.length}')),
                    ButtonSegment(value: _Filtro.todos, label: Text('Todos ${todos.length}')),
                  ],
                  selected: {filtro},
                  onSelectionChanged: (s) => setState(() => _filtro = s.first),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => sincronizarConAviso(context, ref),
                child: items.isEmpty
                    ? ListView(children: [_vacio(filtro, todos.isEmpty)])
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => TarjetaCliente(item: items[i]),
                      ),
              ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _vacio(_Filtro filtro, bool sectorVacio) {
    if (_busqueda.isNotEmpty) {
      return EstadoVacio(
        icono: Icons.search_off,
        titulo: 'Nadie en ${widget.nombre} coincide con «$_busqueda»',
        accion: OutlinedButton(onPressed: _limpiarBusqueda, child: const Text('Limpiar búsqueda')),
      );
    }
    if (sectorVacio) return const EstadoVacio(icono: Icons.task_alt, titulo: 'No queda nadie en este sector');
    return switch (filtro) {
      _Filtro.porCobrar => const EstadoVacio(icono: Icons.task_alt, titulo: 'Sector completo', texto: 'No queda nadie por cobrar aquí.'),
      _Filtro.pagaron => const EstadoVacio(icono: Icons.payments_outlined, titulo: 'Aún nadie pagó hoy en este sector'),
      _Filtro.todos => const EstadoVacio(icono: Icons.task_alt, titulo: 'No queda nadie en este sector'),
    };
  }
}

/// Lo que el cobrador necesita de un vistazo: a quién, dónde, en qué situación y cuánto cobrar.
class TarjetaCliente extends StatelessWidget {
  const TarjetaCliente({super.key, required this.item, this.mostrarSector = false});
  final ItemDelDia item;
  final bool mostrarSector;

  @override
  Widget build(BuildContext context) {
    final v = item.vista;
    final s = item.situacion;
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final estado = context.estado;
    final monto = item.pagoHoy ? item.cobradoHoy : (v.porVisita < v.credito.saldo ? v.porVisita : v.credito.saldo);

    // Un solo estado por tarjeta, el más urgente.
    final (Color color, IconData icono, String? etiqueta) = item.pagoHoy
        ? (estado.exito, Icons.check_rounded, null)
        : s.atrasado > 0
            ? (colores.error, Icons.priority_high_rounded, 'Atrasado ${dinero(s.atrasado)}')
            : s.faltaMesActual > 0
                ? (estado.aviso, Icons.schedule_rounded, 'Falta del mes ${dinero(s.faltaMesActual)}')
                : (estado.exito, Icons.thumb_up_alt_outlined, 'Al día');
    final lugar = [
      'N.º ${v.credito.numero}',
      if (mostrarSector) v.sector?.nombre ?? 'Sin sector',
      v.cliente.direccion,
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CartillaPantalla(creditoId: v.credito.id))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Row(children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icono, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${v.cliente.apellidos} ${v.cliente.nombres}', style: tema.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(
                  lugar,
                  style: tema.textTheme.bodySmall!.copyWith(color: colores.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (etiqueta != null) ...[const SizedBox(height: 6), Etiqueta(etiqueta, color: color)],
              ]),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(
                dinero(monto),
                style: tema.textTheme.titleMedium!.merge(cifras).copyWith(color: item.pagoHoy ? estado.exito : colores.onSurface, fontWeight: FontWeight.w700),
              ),
              Text(
                item.pagoHoy ? 'pagó hoy' : textoFrecuencia(v.frecuencia).toLowerCase(),
                style: tema.textTheme.labelSmall!.copyWith(color: item.pagoHoy ? estado.exito : colores.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text('saldo ${dinero(v.credito.saldo)}', style: tema.textTheme.labelSmall!.merge(cifras).copyWith(color: colores.onSurfaceVariant)),
            ]),
          ]),
        ),
      ),
    );
  }
}
