import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gd_cobro/datos/base_local.dart';

void main() {
  test('la base local queda cifrada: sin la clave no se puede leer', () async {
    final dir = await Directory.systemTemp.createTemp('gd_cobro');
    final archivo = File('${dir.path}/prueba.sqlite');
    BaseLocal abrir(String? clave) => BaseLocal(NativeDatabase(
          archivo,
          setup: (db) {
            if (clave != null) db.execute("PRAGMA key = '$clave'");
          },
        ));

    final db = abrir('clave-secreta');
    await db.guardarAjuste('prefijoRecibo', 'R1');
    await db.close();

    expect(String.fromCharCodes(await archivo.readAsBytes()).contains('prefijoRecibo'), isFalse);

    final sinClave = abrir(null);
    await expectLater(sinClave.ajuste('prefijoRecibo'), throwsA(anything));
    await sinClave.close();

    final conClave = abrir('clave-secreta');
    expect(await conClave.ajuste('prefijoRecibo'), 'R1');
    await conClave.close();
    await dir.delete(recursive: true);
  });
}
