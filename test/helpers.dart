import 'dart:io';

import 'package:flutter/services.dart';

/// Gerçek yazı tiplerini yükler. Yüklenmezse test yazı tipi her harfi geniş
/// bir kare çizer ve satırlar yanlışlıkla taşar.
Future<void> loadFonts() async {
  final inter = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$w.ttf'));
  }
  await inter.load();
  final tight = FontLoader('InterTight');
  for (final w in ['Medium', 'SemiBold', 'Bold']) {
    tight.addFont(rootBundle.load('assets/fonts/InterTight-$w.ttf'));
  }
  await tight.load();
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final f = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (f.existsSync()) {
      final icons = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      await icons.load();
    }
  }
}
