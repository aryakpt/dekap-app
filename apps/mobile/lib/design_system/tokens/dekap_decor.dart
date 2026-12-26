import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class DekapTint {
  const DekapTint(this.background, this.foreground, this.accent);

  final Color background;
  final Color foreground;
  final Color accent;

  static DekapTint lerp(DekapTint a, DekapTint b, double t) => DekapTint(
        Color.lerp(a.background, b.background, t)!,
        Color.lerp(a.foreground, b.foreground, t)!,
        Color.lerp(a.accent, b.accent, t)!,
      );
}

@immutable
class DekapDecor extends ThemeExtension<DekapDecor> {
  const DekapDecor({
    required this.coral,
    required this.lilac,
    required this.sky,
    required this.butter,
    required this.mint,
  });
  final DekapTint coral;
  final DekapTint lilac;
  final DekapTint sky;
  final DekapTint butter;
  final DekapTint mint;

  static const light = DekapDecor(
    coral: DekapTint(
        DekapPalette.coral100, DekapPalette.coral800, DekapPalette.coral600),
    lilac: DekapTint(
        DekapPalette.lilac100, DekapPalette.lilac800, DekapPalette.lilac600),
    sky: DekapTint(
        DekapPalette.sky100, DekapPalette.sky800, DekapPalette.sky600),
    butter: DekapTint(
        DekapPalette.butter100, DekapPalette.butter800, DekapPalette.butter600),
    mint: DekapTint(
        DekapPalette.mint100, DekapPalette.mint800, DekapPalette.mint600),
  );

  static const dark = DekapDecor(
    coral: DekapTint(
        DekapPalette.coral900, DekapPalette.coral200, DekapPalette.coral400),
    lilac: DekapTint(
        DekapPalette.lilac900, DekapPalette.lilac200, DekapPalette.lilac400),
    sky: DekapTint(
        DekapPalette.sky900, DekapPalette.sky200, DekapPalette.sky400),
    butter: DekapTint(
        DekapPalette.butter900, DekapPalette.butter200, DekapPalette.butter400),
    mint: DekapTint(
        DekapPalette.mint900, DekapPalette.mint200, DekapPalette.mint400),
  );

  @override
  DekapDecor copyWith({
    DekapTint? coral,
    DekapTint? lilac,
    DekapTint? sky,
    DekapTint? butter,
    DekapTint? mint,
  }) =>
      DekapDecor(
        coral: coral ?? this.coral,
        lilac: lilac ?? this.lilac,
        sky: sky ?? this.sky,
        butter: butter ?? this.butter,
        mint: mint ?? this.mint,
      );

  @override
  DekapDecor lerp(ThemeExtension<DekapDecor>? other, double t) {
    if (other is! DekapDecor) return this;
    return DekapDecor(
      coral: DekapTint.lerp(coral, other.coral, t),
      lilac: DekapTint.lerp(lilac, other.lilac, t),
      sky: DekapTint.lerp(sky, other.sky, t),
      butter: DekapTint.lerp(butter, other.butter, t),
      mint: DekapTint.lerp(mint, other.mint, t),
    );
  }
}
