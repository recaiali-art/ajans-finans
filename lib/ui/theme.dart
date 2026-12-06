import 'package:flutter/material.dart';

/// Tasarım tuvalindeki renkler (bkz. docs/tasarim.md). Ekranlara hex gömme;
/// buradan al.
abstract final class Af {
  static const lime = Color(0xFFD3F36A);
  static const ink = Color(0xFF111111);
  static const page = Color(0xFFE4E4E4);
  static const card = Color(0xFFFFFFFF);
  static const graphite = Color(0xFF5E5E5E);
  static const text2 = Color(0xFF555555);
  static const text3 = Color(0xFFA3A3A3);
  static const line = Color(0xFFEBEBEB);
  static const navLine = Color(0xFFDDDDDD);
  static const up = Color(0xFF15803D);
  static const down = Color(0xFFDC2626);

  /// Beyaz kutuda etiket yazısı.
  static const label = Color(0xFF3D3D3D);

  /// Koyu gri kutuda ikincil yazı.
  static const onGraphite = Color(0xFFE6E6E6);

  /// Eski veri uyarısı (çerçeve) ve uyarı yazısı.
  static const warnLine = Color(0xFFDC2626);
  static const warnText = Color(0xFFB91C1C);

  static const radiusSmall = 18.0;
  static const radiusCard = 22.0;

  static const display = 'InterTight';
  static const body = 'Inter';

  /// Rakamlar eşit genişlikte (tabular).
  static const tabular = [FontFeature.tabularFigures()];
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Af.lime,
    primary: Af.ink,
    onPrimary: Colors.white,
    secondary: Af.lime,
    onSecondary: Af.ink,
    surface: Af.card,
    onSurface: Af.ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Af.page,
    fontFamily: Af.body,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontFamily: Af.display,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: Af.ink,
      ),
      titleMedium: TextStyle(
        fontFamily: Af.display,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Af.ink,
      ),
      bodyMedium: TextStyle(fontSize: 14, color: Af.ink),
      bodySmall: TextStyle(fontSize: 12, color: Af.text2),
    ),
  );
}
