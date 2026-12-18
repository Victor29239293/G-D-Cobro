import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'estado/proveedores.dart';
import 'pantallas/inicio.dart';
import 'pantallas/login.dart';
import 'pantallas/supervisor.dart';
import 'pantallas/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_EC');
  runApp(const ProviderScope(child: AppCobro()));
}

class AppCobro extends ConsumerWidget {
  const AppCobro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    return MaterialApp(
      title: 'G&D Cobro',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es', 'EC'),
      supportedLocales: const [Locale('es', 'EC')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: temaApp(Brightness.light),
      darkTheme: temaApp(Brightness.dark),
      home: sesion.when(
        data: (s) => s == null
            ? const LoginPantalla()
            : s.esSupervisor
                ? const SupervisorPantalla()
                : const InicioPantalla(),
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      ),
    );
  }
}
