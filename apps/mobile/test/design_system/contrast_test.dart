import 'package:dekap/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final (mode, c, d) in [
    ('terang', DekapColors.light, DekapDecor.light),
    ('gelap', DekapColors.dark, DekapDecor.dark),
  ]) {
    test('teks terbaca di atas kartu pastel, mode $mode', () {
      for (final tint in [d.coral, d.lilac, d.sky, d.butter, d.mint]) {
        for (final text in [
          c.foreground,
          c.foregroundMuted,
          c.onErrorSubtle,
          tint.foreground,
        ]) {
          expect(_ratio(text, tint.background), greaterThanOrEqualTo(4.5),
              reason: '$text di atas ${tint.background}');
        }
        expect(_ratio(tint.accent, c.surface), greaterThanOrEqualTo(3));
      }
    });

    test('teks tombol dan tautan terbaca, mode $mode', () {
      for (final fill in [
        c.buttonPrimaryBg,
        c.buttonPrimaryBgHover,
        c.buttonPrimaryBgPressed,
      ]) {
        expect(_ratio(c.buttonPrimaryFg, fill), greaterThanOrEqualTo(4.5));
      }
      for (final page in [c.background, c.surface]) {
        for (final text in [
          c.primary,
          c.error,
          c.foregroundMuted,
          c.foregroundSubtle,
        ]) {
          expect(_ratio(text, page), greaterThanOrEqualTo(4.5),
              reason: '$text di atas $page');
        }
      }
    });
  }
}
