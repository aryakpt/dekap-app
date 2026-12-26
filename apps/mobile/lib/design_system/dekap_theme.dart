import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:dekap/design_system/tokens/dekap_colors.dart';
import 'package:dekap/design_system/tokens/dekap_component_tokens.dart';
import 'package:dekap/design_system/tokens/dekap_decor.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:dekap/design_system/tokens/dekap_typography.dart';

abstract final class DekapTheme {
  static ThemeData get light =>
      _build(DekapColors.light, DekapDecor.light, Brightness.light);
  static ThemeData get dark =>
      _build(DekapColors.dark, DekapDecor.dark, Brightness.dark);

  static ThemeData _build(
      DekapColors c, DekapDecor decor, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primarySubtle,
      onPrimaryContainer: c.onPrimarySubtle,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      secondaryContainer: c.secondarySubtle,
      onSecondaryContainer: c.onSecondarySubtle,
      tertiary: c.info,
      onTertiary: c.onInfo,
      tertiaryContainer: c.infoSubtle,
      onTertiaryContainer: c.onInfoSubtle,
      error: c.error,
      onError: c.onError,
      errorContainer: c.errorSubtle,
      onErrorContainer: c.onErrorSubtle,
      surface: c.surface,
      onSurface: c.foreground,
      onSurfaceVariant: c.foregroundMuted,
      surfaceDim: c.surfaceSunken,
      surfaceBright: c.surface,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.background,
      surfaceContainer: c.surfaceMuted,
      surfaceContainerHigh: c.surfaceMuted,
      surfaceContainerHighest: c.surfaceSunken,
      outline: c.borderStrong,
      outlineVariant: c.border,
      shadow: DekapPalette.sand950,
      scrim: c.scrim,
      inverseSurface: c.inverseSurface,
      onInverseSurface: c.onInverseSurface,
      inversePrimary: c.primarySubtle,
      surfaceTint: Colors.transparent,
    );

    final textTheme = const TextTheme(
      displaySmall: DekapType.display,
      headlineLarge: DekapType.h1,
      headlineMedium: DekapType.h2,
      headlineSmall: DekapType.h3,
      titleLarge: DekapType.title,
      titleMedium: DekapType.bodyStrong,
      titleSmall: DekapType.label,
      bodyLarge: DekapType.body,
      bodyMedium: DekapType.bodySm,
      bodySmall: DekapType.caption,
      labelLarge: DekapType.label,
      labelMedium: DekapType.caption,
      labelSmall: DekapType.caption,
    ).apply(bodyColor: c.foreground, displayColor: c.foreground);

    const controlShape = RoundedRectangleBorder(
      borderRadius:
          BorderRadius.all(Radius.circular(DekapComponentSize.buttonRadius)),
    );
    const buttonPadding = EdgeInsets.symmetric(
        horizontal: DekapComponentSize.buttonPaddingX,
        vertical: DekapComponentSize.buttonPaddingY);
    const buttonMinSize =
        Size(DekapSize.touchMin, DekapComponentSize.buttonHeightMd);
    final focusRing = BorderSide(
        color: c.focusRing,
        width: DekapComponentSize.focusRingWidth,
        strokeAlign: BorderSide.strokeAlignOutside);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      dividerColor: c.border,
      disabledColor: c.onDisabled,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      splashFactory: InkRipple.splashFactory,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      extensions: [c, decor],
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
              Size(DekapSize.touchMin, DekapComponentSize.buttonHeightLg)),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(controlShape),
          textStyle: const WidgetStatePropertyAll(DekapType.bodyStrong),
          elevation: const WidgetStatePropertyAll(0),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) return c.buttonDisabledBg;
            if (s.contains(WidgetState.pressed)) {
              return c.buttonPrimaryBgPressed;
            }
            if (s.contains(WidgetState.hovered)) return c.buttonPrimaryBgHover;
            return c.buttonPrimaryBg;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? c.buttonDisabledFg
                : c.buttonPrimaryFg,
          ),
          side: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.focused) ? focusRing : BorderSide.none,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
              Size(DekapSize.touchMin, DekapComponentSize.buttonHeightLg)),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(controlShape),
          textStyle: const WidgetStatePropertyAll(DekapType.bodyStrong),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) return c.buttonDisabledBg;
            if (s.contains(WidgetState.pressed) ||
                s.contains(WidgetState.hovered)) {
              return c.buttonSecondaryBgHover;
            }
            return c.buttonSecondaryBg;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? c.buttonDisabledFg
                : c.buttonSecondaryFg,
          ),
          side: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) {
              return BorderSide(color: c.border);
            }
            if (s.contains(WidgetState.focused)) return focusRing;
            return BorderSide(color: c.buttonSecondaryBorder);
          }),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonMinSize),
          padding: const WidgetStatePropertyAll(buttonPadding),
          shape: const WidgetStatePropertyAll(controlShape),
          textStyle: const WidgetStatePropertyAll(DekapType.bodyStrong),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) return Colors.transparent;
            if (s.contains(WidgetState.pressed)) return c.surfaceSunken;
            if (s.contains(WidgetState.hovered)) return c.buttonGhostBgHover;
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? c.buttonDisabledFg
                : c.buttonGhostFg,
          ),
          side: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.focused) ? focusRing : BorderSide.none,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize:
              const WidgetStatePropertyAll(Size.square(DekapSize.touchMin)),
          iconSize: const WidgetStatePropertyAll(DekapSize.iconMd),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.disabled) ? c.onDisabled : c.foreground,
          ),
          side: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.focused) ? focusRing : BorderSide.none,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 3,
        highlightElevation: 1,
        sizeConstraints: const BoxConstraints.tightFor(
            width: DekapSize.fab, height: DekapSize.fab),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(DekapRadius.lg)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.inputBg,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DekapComponentSize.inputPaddingX,
          vertical: DekapSpace.s3,
        ),
        constraints:
            const BoxConstraints(minHeight: DekapComponentSize.inputHeight),
        hintStyle: DekapType.body.copyWith(color: c.inputPlaceholder),
        labelStyle: DekapType.label.copyWith(color: c.inputLabel),
        floatingLabelStyle: DekapType.label.copyWith(color: c.inputLabel),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        helperStyle: DekapType.bodySm.copyWith(color: c.inputHelper),
        errorStyle: DekapType.bodySm.copyWith(color: c.error),
        errorMaxLines: 10,
        helperMaxLines: 10,
        suffixStyle: DekapType.body.copyWith(color: c.foregroundSubtle),
        iconColor: c.foregroundMuted,
        suffixIconColor: c.foregroundMuted,
        prefixIconColor: c.foregroundMuted,
        border: _inputBorder(c.inputBorder, DekapBorderWidth.thin),
        enabledBorder: _inputBorder(c.inputBorder, DekapBorderWidth.thin),
        hoverColor: Colors.transparent,
        focusedBorder: _inputBorder(c.inputBorderFocus, DekapBorderWidth.thick),
        errorBorder: _inputBorder(c.inputBorderError, DekapBorderWidth.thick),
        focusedErrorBorder:
            _inputBorder(c.inputBorderError, DekapBorderWidth.thick),
        disabledBorder: _inputBorder(c.border, DekapBorderWidth.thin),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primarySubtle,
        selectionHandleColor: c.primary,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(DekapRadius.xs)),
        ),
        side: WidgetStateBorderSide.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return BorderSide.none;
          if (s.contains(WidgetState.disabled)) {
            return BorderSide(color: c.border, width: 2);
          }
          if (s.contains(WidgetState.error)) {
            return BorderSide(color: c.error, width: 2);
          }
          return BorderSide(color: c.borderStrong, width: 2);
        }),
        fillColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) {
            return s.contains(WidgetState.selected)
                ? c.onDisabled
                : Colors.transparent;
          }
          if (s.contains(WidgetState.selected)) return c.primary;
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(c.onPrimary),
        overlayColor: WidgetStatePropertyAll(c.primarySubtle),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return c.onDisabled;
          if (s.contains(WidgetState.selected)) return c.primary;
          return c.borderStrong;
        }),
        overlayColor: WidgetStatePropertyAll(c.primarySubtle),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return c.onDisabled;
          if (s.contains(WidgetState.selected)) return c.onPrimary;
          return c.borderStrong;
        }),
        trackColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return c.disabled;
          if (s.contains(WidgetState.selected)) return c.primary;
          return c.surfaceMuted;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return Colors.transparent;
          if (s.contains(WidgetState.disabled)) return c.border;
          return c.borderStrong;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.primary,
        inactiveTrackColor: c.surfaceSunken,
        thumbColor: c.primary,
        overlayColor: c.primarySubtle,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.surfaceSunken,
        circularTrackColor: c.surfaceSunken,
        linearMinHeight: DekapSpace.s2,
      ),
      cardTheme: CardThemeData(
        color: c.cardBg,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.all(Radius.circular(DekapComponentSize.cardRadius)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.primarySubtle,
        disabledColor: c.disabled,
        checkmarkColor: c.onPrimarySubtle,
        labelStyle: DekapType.label.copyWith(color: c.foreground),
        secondaryLabelStyle: DekapType.label.copyWith(color: c.onPrimarySubtle),
        side: WidgetStateBorderSide.resolveWith((s) {
          if (s.contains(WidgetState.focused)) return focusRing;
          if (s.contains(WidgetState.selected)) {
            return BorderSide(color: c.primary);
          }
          return BorderSide(color: c.borderStrong);
        }),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(
            horizontal: DekapSpace.s3, vertical: DekapSpace.s2),
        showCheckmark: true,
      ),
      dividerTheme: DividerThemeData(
          color: c.border,
          thickness: DekapBorderWidth.thin,
          space: DekapSpace.s4),
      listTileTheme: ListTileThemeData(
        iconColor: c.foregroundMuted,
        textColor: c.foreground,
        titleTextStyle: DekapType.bodyStrong.copyWith(color: c.foreground),
        subtitleTextStyle: DekapType.bodySm.copyWith(color: c.foregroundMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: DekapSpace.screenX),
        minVerticalPadding: DekapSpace.s3,
        selectedColor: c.primary,
        selectedTileColor: c.primarySubtle,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(DekapRadius.sheet)),
        ),
        titleTextStyle: DekapType.h3.copyWith(color: c.foreground),
        contentTextStyle: DekapType.body.copyWith(color: c.foregroundMuted),
        barrierColor: c.scrim,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.surface,
        modalBarrierColor: c.scrim,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: c.borderStrong,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(DekapRadius.sheet)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.inverseSurface,
        contentTextStyle: DekapType.bodySm.copyWith(color: c.onInverseSurface),
        actionTextColor: c.primarySubtle,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(DekapRadius.md)),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.inverseSurface,
          borderRadius: const BorderRadius.all(Radius.circular(DekapRadius.sm)),
        ),
        textStyle: DekapType.caption.copyWith(color: c.onInverseSurface),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: DekapSize.topbarHeight,
        titleTextStyle: DekapType.title.copyWith(color: c.foreground),
        iconTheme: IconThemeData(color: c.foreground, size: DekapSize.iconMd),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: DekapComponentSize.navHeight,
        backgroundColor: c.navBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: c.navIndicator,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              size: DekapSize.iconMd,
              color: s.contains(WidgetState.disabled)
                  ? c.onDisabled
                  : s.contains(WidgetState.selected)
                      ? c.navItemActive
                      : c.navItem,
            )),
        labelTextStyle:
            WidgetStateProperty.resolveWith((s) => DekapType.caption.copyWith(
                  color: s.contains(WidgetState.disabled)
                      ? c.onDisabled
                      : s.contains(WidgetState.selected)
                          ? c.navItemActive
                          : c.navItem,
                  fontWeight:
                      s.contains(WidgetState.selected) ? FontWeight.w700 : null,
                )),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.primary,
        unselectedLabelColor: c.foregroundMuted,
        labelStyle: DekapType.label,
        unselectedLabelStyle: DekapType.label,
        indicatorColor: c.primary,
        dividerColor: c.border,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize:
              const WidgetStatePropertyAll(Size(0, DekapSize.controlSm)),
          textStyle: WidgetStateProperty.resolveWith((s) => s
                  .contains(WidgetState.focused)
              ? DekapType.label.copyWith(decoration: TextDecoration.underline)
              : DekapType.label),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) =>
                s.contains(WidgetState.selected) ? c.primarySubtle : c.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) return c.onDisabled;
            return s.contains(WidgetState.selected)
                ? c.onPrimarySubtle
                : c.foregroundMuted;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: c.borderStrong)),
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: const BorderRadius.all(
            Radius.circular(DekapComponentSize.inputRadius)),
        borderSide: BorderSide(color: color, width: width),
      );
}

abstract final class DekapButtonStyles {
  /// Tombol teks yang rata kiri dengan teks di atasnya.
  static const inline = ButtonStyle(
    padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(vertical: DekapComponentSize.buttonPaddingY)),
    backgroundColor: WidgetStatePropertyAll(Colors.transparent),
    alignment: Alignment.centerLeft,
  );

  static ButtonStyle destructiveText(BuildContext context) => ButtonStyle(
      foregroundColor: WidgetStatePropertyAll(context.dekapColors.error));

  static ButtonStyle destructive(BuildContext context) {
    final c = context.dekapColors;
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return c.buttonDisabledBg;
        if (s.contains(WidgetState.pressed)) {
          return c.buttonDestructiveBgPressed;
        }
        if (s.contains(WidgetState.hovered)) return c.buttonDestructiveBgHover;
        return c.buttonDestructiveBg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? c.buttonDisabledFg
            : c.buttonDestructiveFg,
      ),
    );
  }
}

abstract final class DekapLayout {
  /// Jarak tepi yang menjaga isi tetap mudah dibaca di layar lebar.
  static double gutter(BuildContext context, {double min = DekapSpace.s5}) =>
      max(min, (MediaQuery.sizeOf(context).width - DekapSize.contentMax) / 2);
}

abstract final class DekapMotion {
  static Duration duration(BuildContext context, Duration d) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : d;
}

extension DekapThemeContext on BuildContext {
  DekapColors get dekapColors => Theme.of(this).extension<DekapColors>()!;
  DekapDecor get dekapDecor => Theme.of(this).extension<DekapDecor>()!;
}
