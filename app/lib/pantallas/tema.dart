import 'package:material_ui/material_ui.dart';

const _semilla = Color(0xFF1D4E89);

/// Colores de estado que Material no trae (pagado, por cobrar), con su versión oscura.
class ColoresEstado extends ThemeExtension<ColoresEstado> {
  const ColoresEstado({required this.exito, required this.aviso});
  final Color exito;
  final Color aviso;

  static const claro = ColoresEstado(exito: Color(0xFF1B6C3A), aviso: Color(0xFF8A5100));
  static const oscuro = ColoresEstado(exito: Color(0xFF7FD69A), aviso: Color(0xFFFFB86B));

  @override
  ColoresEstado copyWith({Color? exito, Color? aviso}) => ColoresEstado(exito: exito ?? this.exito, aviso: aviso ?? this.aviso);

  @override
  ColoresEstado lerp(ColoresEstado? otro, double t) =>
      otro == null ? this : ColoresEstado(exito: Color.lerp(exito, otro.exito, t)!, aviso: Color.lerp(aviso, otro.aviso, t)!);
}

extension TemaContexto on BuildContext {
  ColoresEstado get estado => Theme.of(this).extension<ColoresEstado>()!;
}

/// Cifras con ancho fijo para que los montos queden alineados en columnas.
const cifras = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

ThemeData temaApp(Brightness brillo) {
  final esquema = ColorScheme.fromSeed(seedColor: _semilla, brightness: brillo);
  final base = ThemeData(colorScheme: esquema, useMaterial3: true);
  final redondeo = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  // Botones de al menos 52 dp de alto: se usan con una mano y caminando.
  const alto = Size(64, 52);
  return base.copyWith(
    extensions: [brillo == Brightness.light ? ColoresEstado.claro : ColoresEstado.oscuro],
    inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: alto, shape: redondeo, textStyle: base.textTheme.titleSmall)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: alto, shape: redondeo, textStyle: base.textTheme.titleSmall)),
    cardTheme: CardThemeData(elevation: 0, color: esquema.surfaceContainerLow, shape: redondeo, margin: EdgeInsets.zero),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    bottomSheetTheme: const BottomSheetThemeData(showDragHandle: true),
  );
}
