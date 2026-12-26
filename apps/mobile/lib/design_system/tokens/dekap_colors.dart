import 'package:material_ui/material_ui.dart';

import 'package:dekap/design_system/tokens/dekap_primitives.dart';

@immutable
class DekapColors extends ThemeExtension<DekapColors> {
  const DekapColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceSunken,
    required this.foreground,
    required this.foregroundMuted,
    required this.foregroundSubtle,
    required this.border,
    required this.borderStrong,
    required this.primary,
    required this.primaryHover,
    required this.primaryPressed,
    required this.onPrimary,
    required this.primarySubtle,
    required this.onPrimarySubtle,
    required this.secondary,
    required this.secondaryHover,
    required this.onSecondary,
    required this.secondarySubtle,
    required this.onSecondarySubtle,
    required this.ring,
    required this.success,
    required this.onSuccess,
    required this.successSubtle,
    required this.onSuccessSubtle,
    required this.warning,
    required this.onWarning,
    required this.warningSubtle,
    required this.onWarningSubtle,
    required this.error,
    required this.errorHover,
    required this.errorPressed,
    required this.onError,
    required this.errorSubtle,
    required this.onErrorSubtle,
    required this.info,
    required this.onInfo,
    required this.infoSubtle,
    required this.onInfoSubtle,
    required this.disabled,
    required this.onDisabled,
    required this.skeleton,
    required this.scrim,
    required this.inverseSurface,
    required this.onInverseSurface,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color surfaceSunken;
  final Color foreground;
  final Color foregroundMuted;
  final Color foregroundSubtle;
  final Color border;
  final Color borderStrong;
  final Color primary;
  final Color primaryHover;
  final Color primaryPressed;
  final Color onPrimary;
  final Color primarySubtle;
  final Color onPrimarySubtle;
  final Color secondary;
  final Color secondaryHover;
  final Color onSecondary;
  final Color secondarySubtle;
  final Color onSecondarySubtle;
  final Color ring;
  final Color success;
  final Color onSuccess;
  final Color successSubtle;
  final Color onSuccessSubtle;
  final Color warning;
  final Color onWarning;
  final Color warningSubtle;
  final Color onWarningSubtle;
  final Color error;
  final Color errorHover;
  final Color errorPressed;
  final Color onError;
  final Color errorSubtle;
  final Color onErrorSubtle;
  final Color info;
  final Color onInfo;
  final Color infoSubtle;
  final Color onInfoSubtle;
  final Color disabled;
  final Color onDisabled;
  final Color skeleton;
  final Color scrim;
  final Color inverseSurface;
  final Color onInverseSurface;

  static const light = DekapColors(
    background: DekapPalette.cream50,
    surface: DekapPalette.gray0,
    surfaceMuted: DekapPalette.cream100,
    surfaceSunken: DekapPalette.cream200,
    foreground: DekapPalette.gray900,
    foregroundMuted: DekapPalette.gray700,
    foregroundSubtle: DekapPalette.gray600,
    border: DekapPalette.cream200,
    borderStrong: DekapPalette.gray500,
    primary: DekapPalette.coral600,
    primaryHover: DekapPalette.coral700,
    primaryPressed: DekapPalette.coral800,
    onPrimary: DekapPalette.gray0,
    primarySubtle: DekapPalette.coral50,
    onPrimarySubtle: DekapPalette.coral800,
    secondary: DekapPalette.lilac600,
    secondaryHover: DekapPalette.lilac800,
    onSecondary: DekapPalette.gray0,
    secondarySubtle: DekapPalette.lilac100,
    onSecondarySubtle: DekapPalette.lilac800,
    ring: DekapPalette.gray900,
    success: DekapPalette.green600,
    onSuccess: DekapPalette.gray0,
    successSubtle: DekapPalette.green50,
    onSuccessSubtle: DekapPalette.green700,
    warning: DekapPalette.amber600,
    onWarning: DekapPalette.gray0,
    warningSubtle: DekapPalette.amber50,
    onWarningSubtle: DekapPalette.amber700,
    error: DekapPalette.red600,
    errorHover: DekapPalette.red700,
    errorPressed: DekapPalette.red900,
    onError: DekapPalette.gray0,
    errorSubtle: DekapPalette.red50,
    onErrorSubtle: DekapPalette.red700,
    info: DekapPalette.blue600,
    onInfo: DekapPalette.gray0,
    infoSubtle: DekapPalette.blue50,
    onInfoSubtle: DekapPalette.blue700,
    disabled: DekapPalette.cream100,
    onDisabled: DekapPalette.gray500,
    skeleton: DekapPalette.cream200,
    scrim: DekapPalette.blackA50,
    inverseSurface: DekapPalette.gray900,
    onInverseSurface: DekapPalette.gray50,
  );

  static const dark = DekapColors(
    background: DekapPalette.gray950,
    surface: DekapPalette.gray900,
    surfaceMuted: DekapPalette.gray850,
    surfaceSunken: DekapPalette.gray950,
    foreground: DekapPalette.gray50,
    foregroundMuted: DekapPalette.gray300,
    foregroundSubtle: DekapPalette.gray400,
    border: DekapPalette.gray800,
    borderStrong: DekapPalette.gray500,
    primary: DekapPalette.coral400,
    primaryHover: DekapPalette.coral300,
    primaryPressed: DekapPalette.coral200,
    onPrimary: DekapPalette.coral950,
    primarySubtle: DekapPalette.coral950,
    onPrimarySubtle: DekapPalette.coral200,
    secondary: DekapPalette.lilac400,
    secondaryHover: DekapPalette.lilac200,
    onSecondary: DekapPalette.lilac900,
    secondarySubtle: DekapPalette.lilac900,
    onSecondarySubtle: DekapPalette.lilac200,
    ring: DekapPalette.gray50,
    success: DekapPalette.green400,
    onSuccess: DekapPalette.green950,
    successSubtle: DekapPalette.green950,
    onSuccessSubtle: DekapPalette.green300,
    warning: DekapPalette.amber400,
    onWarning: DekapPalette.amber950,
    warningSubtle: DekapPalette.amber950,
    onWarningSubtle: DekapPalette.amber300,
    error: DekapPalette.red400,
    errorHover: DekapPalette.red300,
    errorPressed: DekapPalette.red100,
    onError: DekapPalette.red950,
    errorSubtle: DekapPalette.red950,
    onErrorSubtle: DekapPalette.red300,
    info: DekapPalette.blue400,
    onInfo: DekapPalette.blue950,
    infoSubtle: DekapPalette.blue950,
    onInfoSubtle: DekapPalette.blue300,
    disabled: DekapPalette.gray850,
    onDisabled: DekapPalette.gray500,
    skeleton: DekapPalette.gray800,
    scrim: DekapPalette.blackA50,
    inverseSurface: DekapPalette.gray50,
    onInverseSurface: DekapPalette.gray900,
  );

  @override
  DekapColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceSunken,
    Color? foreground,
    Color? foregroundMuted,
    Color? foregroundSubtle,
    Color? border,
    Color? borderStrong,
    Color? primary,
    Color? primaryHover,
    Color? primaryPressed,
    Color? onPrimary,
    Color? primarySubtle,
    Color? onPrimarySubtle,
    Color? secondary,
    Color? secondaryHover,
    Color? onSecondary,
    Color? secondarySubtle,
    Color? onSecondarySubtle,
    Color? ring,
    Color? success,
    Color? onSuccess,
    Color? successSubtle,
    Color? onSuccessSubtle,
    Color? warning,
    Color? onWarning,
    Color? warningSubtle,
    Color? onWarningSubtle,
    Color? error,
    Color? errorHover,
    Color? errorPressed,
    Color? onError,
    Color? errorSubtle,
    Color? onErrorSubtle,
    Color? info,
    Color? onInfo,
    Color? infoSubtle,
    Color? onInfoSubtle,
    Color? disabled,
    Color? onDisabled,
    Color? skeleton,
    Color? scrim,
    Color? inverseSurface,
    Color? onInverseSurface,
  }) {
    return DekapColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      foreground: foreground ?? this.foreground,
      foregroundMuted: foregroundMuted ?? this.foregroundMuted,
      foregroundSubtle: foregroundSubtle ?? this.foregroundSubtle,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySubtle: primarySubtle ?? this.primarySubtle,
      onPrimarySubtle: onPrimarySubtle ?? this.onPrimarySubtle,
      secondary: secondary ?? this.secondary,
      secondaryHover: secondaryHover ?? this.secondaryHover,
      onSecondary: onSecondary ?? this.onSecondary,
      secondarySubtle: secondarySubtle ?? this.secondarySubtle,
      onSecondarySubtle: onSecondarySubtle ?? this.onSecondarySubtle,
      ring: ring ?? this.ring,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successSubtle: successSubtle ?? this.successSubtle,
      onSuccessSubtle: onSuccessSubtle ?? this.onSuccessSubtle,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningSubtle: warningSubtle ?? this.warningSubtle,
      onWarningSubtle: onWarningSubtle ?? this.onWarningSubtle,
      error: error ?? this.error,
      errorHover: errorHover ?? this.errorHover,
      errorPressed: errorPressed ?? this.errorPressed,
      onError: onError ?? this.onError,
      errorSubtle: errorSubtle ?? this.errorSubtle,
      onErrorSubtle: onErrorSubtle ?? this.onErrorSubtle,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoSubtle: infoSubtle ?? this.infoSubtle,
      onInfoSubtle: onInfoSubtle ?? this.onInfoSubtle,
      disabled: disabled ?? this.disabled,
      onDisabled: onDisabled ?? this.onDisabled,
      skeleton: skeleton ?? this.skeleton,
      scrim: scrim ?? this.scrim,
      inverseSurface: inverseSurface ?? this.inverseSurface,
      onInverseSurface: onInverseSurface ?? this.onInverseSurface,
    );
  }

  @override
  DekapColors lerp(ThemeExtension<DekapColors>? other, double t) {
    if (other is! DekapColors) return this;
    return DekapColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      foregroundMuted: Color.lerp(foregroundMuted, other.foregroundMuted, t)!,
      foregroundSubtle:
          Color.lerp(foregroundSubtle, other.foregroundSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primarySubtle: Color.lerp(primarySubtle, other.primarySubtle, t)!,
      onPrimarySubtle: Color.lerp(onPrimarySubtle, other.onPrimarySubtle, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryHover: Color.lerp(secondaryHover, other.secondaryHover, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      secondarySubtle: Color.lerp(secondarySubtle, other.secondarySubtle, t)!,
      onSecondarySubtle:
          Color.lerp(onSecondarySubtle, other.onSecondarySubtle, t)!,
      ring: Color.lerp(ring, other.ring, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successSubtle: Color.lerp(successSubtle, other.successSubtle, t)!,
      onSuccessSubtle: Color.lerp(onSuccessSubtle, other.onSuccessSubtle, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningSubtle: Color.lerp(warningSubtle, other.warningSubtle, t)!,
      onWarningSubtle: Color.lerp(onWarningSubtle, other.onWarningSubtle, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorHover: Color.lerp(errorHover, other.errorHover, t)!,
      errorPressed: Color.lerp(errorPressed, other.errorPressed, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorSubtle: Color.lerp(errorSubtle, other.errorSubtle, t)!,
      onErrorSubtle: Color.lerp(onErrorSubtle, other.onErrorSubtle, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoSubtle: Color.lerp(infoSubtle, other.infoSubtle, t)!,
      onInfoSubtle: Color.lerp(onInfoSubtle, other.onInfoSubtle, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
      onDisabled: Color.lerp(onDisabled, other.onDisabled, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      inverseSurface: Color.lerp(inverseSurface, other.inverseSurface, t)!,
      onInverseSurface:
          Color.lerp(onInverseSurface, other.onInverseSurface, t)!,
    );
  }
}
