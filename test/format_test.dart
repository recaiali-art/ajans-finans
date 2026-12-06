import 'package:ajans_finans/core/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uzun tarih Türkçe yazılır', () {
    expect(uzunTarih(DateTime(2026, 12, 6)), '6 Aralık Pazar');
    expect(uzunTarih(DateTime(2026, 1, 5)), '5 Ocak Pazartesi');
  });

  test('kısa zaman iki haneli yazılır', () {
    expect(kisaZaman(DateTime(2026, 3, 4, 9, 5)), '04.03 09:05');
  });

  test('sayılar Türkçe biçimde yazılır', () {
    expect(sayi(10021.456), '10.021,46');
    expect(sayi(44.18), '44,18');
    expect(sayi(999), '999,00');
    expect(sayi(1000000, basamak: 0), '1.000.000');
    expect(sayi(-1234.5), '−1.234,50');
  });

  test('eksik sayı sıfır değil tire olarak yazılır', () {
    expect(sayi(null), '—');
    expect(yuzde(null), '—');
  });

  test('yüzde işaretli yazılır', () {
    expect(yuzde(0.34), '+%0,34');
    expect(yuzde(-0.8), '−%0,80');
    expect(yuzde(0), '%0,00');
  });

  test('kur 4 basamak ve bülten günü saatsiz yazılır', () {
    expect(sayi(44.2029, basamak: 4), '44,2029');
    expect(bultenGunuYazi(DateTime(2026, 12, 5)), '05.12');
  });
}
