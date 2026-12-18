import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../datos/repositorio.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'comun.dart';
import 'tema.dart';

/// Datos del negocio tal como salen en la cartilla de papel.
const _negocio = 'Créditos La Gloria de Dios';
const _ruc = 'R.U.C. 0920847027001';
const _giro = 'Venta al por menor de colchones, cubrecamas, artículos de plástico y artefactos electrodomésticos a pedido';
const _contacto = 'Cdla. Las Piñas, calles Armando Jiménez Principal · Telf. 098 156 8545 · 095 977 6375';

const _azul = Color(0xFF1D4E89);
const _rojo = Color(0xFFC62828);
const _tinta = Color(0xFF1F2933);
const _gris = Color(0xFF5F6B7A);
const _linea = Color(0xFFB8C4D6);

final _fechaCorta = DateFormat('dd/MM/yy', 'es_EC');
final _fechaLarga = DateFormat('d MMM yyyy', 'es_EC');

DateTime _local(DateTime utc) => utc.toUtc().subtract(const Duration(hours: 5));

/// Un renglón de la cartilla: fecha del pago, cuánto abonó y cómo quedó el saldo.
class FilaCartilla {
  const FilaCartilla(this.fecha, this.abono, this.saldo);

  /// null para los pagos anteriores al sistema, que no tienen fecha.
  final DateTime? fecha;
  final int abono;
  final int saldo;
}

/// Renglones en orden de fecha. El saldo se reconstruye hacia atrás desde el saldo actual,
/// así cuadra aunque haya pagos de la cartilla de papel que no se cargaron uno por uno.
List<FilaCartilla> filasCartilla(CreditoVista v) {
  final total = v.cuotas.fold(0, (t, c) => t + c.valor);
  final abonos = [...v.abonosVigentes]..sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
  final filas = <FilaCartilla>[];
  var saldo = v.credito.saldo;
  for (final a in abonos.reversed) {
    filas.add(FilaCartilla(_local(a.fechaHora), a.monto, saldo));
    saldo += a.monto;
  }
  final sinDetalle = total - saldo;
  if (sinDetalle > 0) filas.add(FilaCartilla(null, sinDetalle, saldo));
  return filas.reversed.toList();
}

/// Vista previa de la cartilla digital y botón para enviarla como imagen.
class CartillaDigitalPantalla extends ConsumerStatefulWidget {
  const CartillaDigitalPantalla({super.key, required this.vista});
  final CreditoVista vista;

  @override
  ConsumerState<CartillaDigitalPantalla> createState() => _CartillaDigitalPantallaState();
}

class _CartillaDigitalPantallaState extends ConsumerState<CartillaDigitalPantalla> {
  final _marco = GlobalKey();
  bool _enviando = false;
  bool _conSaldo = true;

  Future<void> _enviar() async {
    setState(() => _enviando = true);
    try {
      final limite = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final imagen = await limite.toImage(pixelRatio: 3);
      final png = await imagen.toByteData(format: ui.ImageByteFormat.png);
      imagen.dispose();
      final v = widget.vista;
      final nombre = 'cartilla-${v.credito.numero}.png';
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png', name: nombre)],
        fileNameOverrides: [nombre],
        text: 'Cartilla de su crédito N.º ${v.credito.numero}.${_conSaldo ? ' Saldo pendiente: ${dinero(v.credito.saldo)}.' : ''}',
      ));
    } catch (_) {
      if (mounted) aviso(context, 'No se pudo preparar la imagen. Intente de nuevo.', error: true);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cobrador = ref.watch(sesionProvider).value?.nombre ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Cartilla digital')),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Incluir el saldo'),
              subtitle: Text(_conSaldo ? 'El cliente verá cuánto le falta pagar' : 'Solo se envían los pagos, sin saldos'),
              value: _conSaldo,
              onChanged: _enviando ? null : (v) => setState(() => _conSaldo = v),
            ),
            const SizedBox(height: 4),
            FilledButton.icon(
              onPressed: _enviando ? null : _enviar,
              icon: _enviando
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send_outlined),
              label: const Text('Enviar al cliente'),
            ),
          ]),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        // La cartilla tiene un ancho fijo para que la imagen salga igual en cualquier teléfono.
        child: FittedBox(
          fit: BoxFit.fitWidth,
          child: RepaintBoundary(
            key: _marco,
            child: CartillaDigital(vista: widget.vista, cobrador: cobrador, emitida: DateTime.now(), conSaldo: _conSaldo),
          ),
        ),
      ),
    );
  }
}

/// La cartilla como imagen: siempre en colores claros, como la de papel.
class CartillaDigital extends StatelessWidget {
  const CartillaDigital({super.key, required this.vista, required this.cobrador, required this.emitida, this.conSaldo = true});
  final CreditoVista vista;
  final String cobrador;
  final DateTime emitida;

  /// Sin saldo no se muestra la columna SALDO ni lo que falta pagar.
  final bool conSaldo;

  @override
  Widget build(BuildContext context) {
    final v = vista;
    final filas = filasCartilla(v);
    final total = v.cuotas.fold(0, (t, c) => t + c.valor);
    final s = v.situacionAl(hoyEcuador());
    // Dos columnas de renglones, como la cartilla de papel.
    final mitad = ((filas.length + 1) ~/ 2).clamp(6, 999);
    final izquierda = filas.take(mitad).toList();
    final derecha = filas.skip(mitad).toList();

    return Theme(
      data: temaApp(Brightness.light),
      child: DefaultTextStyle(
        style: const TextStyle(fontSize: 13, color: _tinta, height: 1.3),
        child: Container(
          width: 420,
          color: Colors.white,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _encabezado(v),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _Dato('Nombre', '${v.cliente.apellidos} ${v.cliente.nombres}'),
                Row(children: [
                  Expanded(child: _Dato('Cédula', v.cliente.cedula)),
                  Expanded(child: _Dato('Teléfono', v.cliente.telefono ?? '—')),
                ]),
                _Dato('Artículo', v.credito.articulos),
                _Dato('Dirección', v.cliente.direccion),
                Row(children: [
                  Expanded(child: _Dato('Zona', v.sector?.nombre ?? '—')),
                  Expanded(child: _Dato('Fecha', _fechaCorta.format(v.credito.fechaCredito))),
                ]),
                Row(children: [
                  Expanded(child: _Dato('Plazo', '${v.credito.plazo} × ${dinero(v.credito.cuotaMensual)}')),
                  Expanded(child: _Dato('Pago', '${textoFrecuencia(v.frecuencia)} ${dinero(v.porVisita)}')),
                ]),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: _Tabla(izquierda, renglones: mitad, conSaldo: conSaldo)),
                const SizedBox(width: 8),
                Expanded(child: _Tabla(derecha, renglones: mitad, conSaldo: conSaldo)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: const Color(0xFFEEF3FA), borderRadius: BorderRadius.circular(8)),
                child: Column(children: [
                  // El valor del crédito menos lo pagado daría el saldo, así que también se oculta.
                  if (conSaldo) _Total('Valor del crédito', dinero(total)),
                  _Total('Total pagado', dinero(total - v.credito.saldo), grande: !conSaldo),
                  if (conSaldo) ...[
                    const Divider(height: 14, color: _linea),
                    _Total('Saldo pendiente', dinero(v.credito.saldo), grande: true),
                  ],
                  const SizedBox(height: 4),
                  _Total(
                    'Estado',
                    v.credito.saldo == 0
                        ? 'Cancelado'
                        : s.atrasado > 0
                            ? 'Atrasado ${dinero(s.atrasado)}'
                            : 'Al día',
                    color: s.atrasado > 0 && v.credito.saldo > 0 ? _rojo : const Color(0xFF1B6C3A),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Text(
                'Emitida el ${_fechaLarga.format(_local(emitida))}${cobrador.isEmpty ? '' : ' · Recaudador: $cobrador'}\n'
                'Cartilla digital: conserve esta imagen como constancia de sus pagos.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: _gris),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _encabezado(CreditoVista v) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _azul, width: 3))),
        child: Column(children: [
          Row(children: [
            const _Isotipo(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text(_negocio, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _azul, height: 1.1)),
                const SizedBox(height: 2),
                const Text(_ruc, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _gris)),
                const SizedBox(height: 4),
                Text(
                  'N.º ${v.credito.numero.toString().padLeft(7, '0')}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _rojo, fontFeatures: [FontFeature.tabularFigures()]),
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 8),
          const Text(_giro, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: _gris)),
          const Text(_contacto, textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: _gris)),
        ]),
      );
}

/// El mismo isotipo de la web: techo sobre las iniciales G&D.
class _Isotipo extends StatelessWidget {
  const _Isotipo();

  @override
  Widget build(BuildContext context) => Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(color: _azul, borderRadius: BorderRadius.circular(12)),
        child: Stack(alignment: Alignment.center, children: [
          const Positioned(top: 9, child: Icon(Icons.roofing_rounded, color: Color(0xFFF2B33D), size: 26)),
          const Positioned(
            bottom: 8,
            child: Text('G&D', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          ),
        ]),
      );
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _linea, width: 0.8))),
        child: Text.rich(TextSpan(children: [
          TextSpan(text: '$etiqueta: ', style: const TextStyle(color: _azul, fontWeight: FontWeight.w600)),
          TextSpan(text: valor, style: const TextStyle(fontWeight: FontWeight.w500)),
        ])),
      );
}

/// Tabla FECHA · ABONO · SALDO. Rellena con renglones vacíos para que ambas columnas midan igual.
class _Tabla extends StatelessWidget {
  const _Tabla(this.filas, {required this.renglones, required this.conSaldo});
  final List<FilaCartilla> filas;
  final int renglones;
  final bool conSaldo;

  @override
  Widget build(BuildContext context) {
    const borde = BorderSide(color: _linea, width: 0.8);
    const cifra = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
    TableRow fila(List<String> celdas, {bool titulo = false}) => TableRow(
          decoration: titulo ? const BoxDecoration(color: _azul) : null,
          children: [
            for (final (i, c) in celdas.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                child: Text(
                  c,
                  textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                  style: titulo ? const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700) : cifra.copyWith(fontSize: 12),
                ),
              ),
          ],
        );

    return Table(
      border: const TableBorder(top: borde, bottom: borde, left: borde, right: borde, horizontalInside: borde, verticalInside: borde),
      columnWidths: const {0: FlexColumnWidth(1.3), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1.1)},
      children: [
        fila(['FECHA', 'ABONO', if (conSaldo) 'SALDO'], titulo: true),
        for (final f in filas)
          fila([f.fecha == null ? 'Anterior' : _fechaCorta.format(f.fecha!), _sinSigno(f.abono), if (conSaldo) _sinSigno(f.saldo)]),
        for (var i = filas.length; i < renglones; i++) fila(['', '', if (conSaldo) '']),
      ],
    );
  }

  /// En la tabla no cabe el "$" en cada renglón.
  static String _sinSigno(int centavos) => dinero(centavos).replaceAll(r'$', '').trim();
}

class _Total extends StatelessWidget {
  const _Total(this.etiqueta, this.valor, {this.grande = false, this.color});
  final String etiqueta;
  final String valor;
  final bool grande;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Expanded(child: Text(etiqueta, style: TextStyle(fontSize: grande ? 15 : 13, fontWeight: grande ? FontWeight.w700 : FontWeight.w500))),
          Text(
            valor,
            style: TextStyle(
              fontSize: grande ? 18 : 13,
              fontWeight: FontWeight.w700,
              color: color ?? (grande ? _azul : _tinta),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ]),
      );
}
