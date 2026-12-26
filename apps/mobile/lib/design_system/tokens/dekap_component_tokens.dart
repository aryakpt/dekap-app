import 'package:flutter/painting.dart';

import 'package:dekap/design_system/tokens/dekap_colors.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';

extension DekapComponentColors on DekapColors {
  /// Koral terang untuk bidang, selalu dengan teks gelap [onAccent].
  Color get accent => DekapPalette.coral400;
  Color get onAccent => DekapPalette.gray900;
  Color get brand => DekapPalette.coral500;
  Color get buttonPrimaryBg => accent;
  Color get buttonPrimaryBgHover => DekapPalette.coral300;
  Color get buttonPrimaryBgPressed => DekapPalette.coral500;
  Color get buttonPrimaryFg => onAccent;
  Color get buttonSecondaryBg => surface;
  Color get buttonSecondaryBgHover => primarySubtle;
  Color get buttonSecondaryBorder => primary;
  Color get buttonSecondaryFg => primary;
  Color get buttonGhostBgHover => surfaceMuted;
  Color get buttonGhostFg => primary;
  Color get buttonDestructiveBg => error;
  Color get buttonDestructiveBgHover => errorHover;
  Color get buttonDestructiveBgPressed => errorPressed;
  Color get buttonDestructiveFg => onError;
  Color get buttonDisabledBg => disabled;
  Color get buttonDisabledFg => onDisabled;
  Color get inputBg => surface;
  Color get inputBorder => borderStrong;
  Color get inputBorderFocus => primary;
  Color get inputBorderError => error;
  Color get inputFg => foreground;
  Color get inputPlaceholder => foregroundMuted;
  Color get inputLabel => foreground;
  Color get inputHelper => foregroundMuted;
  Color get cardBg => surface;
  Color get cardBorder => border;
  Color get badgeNeutralBg => surfaceMuted;
  Color get badgeNeutralFg => foregroundMuted;
  Color get navBg => surface;
  Color get navBorder => border;
  Color get navItemActive => primary;
  Color get navItem => foregroundMuted;
  Color get navIndicator => primarySubtle;
  Color get focusRing => ring;
}

abstract final class DekapComponentSize {
  static const double buttonRadius = DekapRadius.button;
  static const double buttonPaddingX = DekapSpace.s5;
  static const double buttonPaddingY = DekapSpace.s2;
  static const double buttonGap = DekapSpace.s2;
  static const double buttonHeightMd = DekapSize.controlMd;
  static const double buttonHeightLg = DekapSize.controlLg;
  static const double inputRadius = DekapRadius.control;
  static const double inputPaddingX = DekapSpace.s4;
  static const double inputHeight = DekapSize.controlMd;
  static const double cardRadius = DekapRadius.card;
  static const double cardPadding = DekapSpace.s5;
  static const double cardGap = DekapSpace.s3;
  static const double badgePaddingX = DekapSpace.s2;
  static const double navHeight = DekapSize.navHeight;
  static const double focusRingWidth = DekapBorderWidth.thick;
}
