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
    required this.gradientTop,
    required this.gradientBottom,
    required this.blobs,
    required this.clay,
    required this.peach,
    required this.sage,
  });

  final Color gradientTop;
  final Color gradientBottom;
  final List<Color> blobs;
  final DekapTint clay;
  final DekapTint peach;
  final DekapTint sage;

  static const light = DekapDecor(
    gradientTop: DekapPalette.clay100,
    gradientBottom: DekapPalette.sand50,
    blobs: [DekapPalette.clay200, DekapPalette.amber100, DekapPalette.sage100],
    clay: DekapTint(
        DekapPalette.clay100, DekapPalette.clay800, DekapPalette.clay600),
    peach: DekapTint(
        DekapPalette.amber100, DekapPalette.amber700, DekapPalette.amber600),
    sage: DekapTint(
        DekapPalette.sage100, DekapPalette.sage800, DekapPalette.sage600),
  );

  static const dark = DekapDecor(
    gradientTop: DekapPalette.clay950,
    gradientBottom: DekapPalette.sand950,
    blobs: [DekapPalette.clay900, DekapPalette.amber950, DekapPalette.sage950],
    clay: DekapTint(
        DekapPalette.clay950, DekapPalette.clay200, DekapPalette.clay400),
    peach: DekapTint(
        DekapPalette.amber950, DekapPalette.amber300, DekapPalette.amber400),
    sage: DekapTint(
        DekapPalette.sage950, DekapPalette.sage200, DekapPalette.sage300),
  );

  @override
  DekapDecor copyWith({Color? gradientTop, Color? gradientBottom}) =>
      DekapDecor(
        gradientTop: gradientTop ?? this.gradientTop,
        gradientBottom: gradientBottom ?? this.gradientBottom,
        blobs: blobs,
        clay: clay,
        peach: peach,
        sage: sage,
      );

  @override
  DekapDecor lerp(ThemeExtension<DekapDecor>? other, double t) {
    if (other is! DekapDecor) return this;
    return DekapDecor(
      gradientTop: Color.lerp(gradientTop, other.gradientTop, t)!,
      gradientBottom: Color.lerp(gradientBottom, other.gradientBottom, t)!,
      blobs: [
        for (var i = 0; i < blobs.length; i++)
          Color.lerp(blobs[i], other.blobs[i], t)!
      ],
      clay: DekapTint.lerp(clay, other.clay, t),
      peach: DekapTint.lerp(peach, other.peach, t),
      sage: DekapTint.lerp(sage, other.sage, t),
    );
  }
}
