// Ekran görüntüsü üretici. Yalnızca SCREENSHOT_DIR tanımlıysa çalışır:
//   SCREENSHOT_DIR=shots flutter test test/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ajans_finans/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

final _dir = Platform.environment['SCREENSHOT_DIR'];

void main() {
  setUpAll(loadFonts);
  final key = GlobalKey();

  Future<void> shoot(WidgetTester t, String name) async {
    await t.pumpAndSettle();
    final ro = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await t.runAsync(() async {
      final image = await ro.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_dir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('ekran görüntüleri', (t) async {
    final takip = await doluTakip();
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: AjansFinansApp(
          kurlar: doluKurlar(),
          takip: takip,
          duyurular: doluDuyurular(),
          now: DateTime(2026, 12, 7, 8),
        ),
      ),
    );
    await shoot(t, '01-ozet');
    await t.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await shoot(t, '01b-ozet-alt');
    await t.tap(find.byKey(const ValueKey('duyuru-tumu')));
    await shoot(t, '01f-duyurular');
    await t.tap(find.byKey(const ValueKey('suzgec-TCMB')));
    await shoot(t, '01g-duyurular-tcmb');
    await t.tap(find.byIcon(Icons.chevron_left));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('takip-tumu')));
    await shoot(t, '01c-takip-listem');
    await t.tap(find.byKey(const ValueKey('duzenle')));
    await shoot(t, '01d-takip-duzenle');
    await t.tap(find.byKey(const ValueKey('takip-ekle')));
    await shoot(t, '01e-takip-ekle');
    await t.tap(find.text('Vazgeç'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('nav-Özet')).last);
    await t.pumpAndSettle();
    var i = 2;
    for (final ad in ['Piyasalar', 'Haberler', 'Arşiv', 'Daha']) {
      await t.tap(find.byKey(ValueKey('nav-$ad')));
      await shoot(t, '0${i++}-${ad.toLowerCase()}');
    }
  }, skip: _dir == null);
}
