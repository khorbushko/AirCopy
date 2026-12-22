import 'package:ac_styleguide/src/color/colors.dart';
import 'package:flutter/material.dart';

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  AppColorsExtension({
    required this.primary,
    required this.primaryDisabled,
    required this.primaryTint,
    required this.primaryDisabledTint,

    required this.secondary,
    required this.secondaryDisabled,
    required this.secondaryDisabledTint,
    required this.secondaryTint,

    required this.outline,
    required this.outlineDisabled,
    required this.outlineTint,
    required this.outlineDisabledTint,

    required this.ghost,
    required this.ghostDisabled,
    required this.ghostTint,
    required this.ghostDisabledTint,

    required this.destructive,
    required this.destructiveDisabled,
    required this.destructiveTint,
    required this.destructiveDisabledTint,

    required this.error,
    required this.errorTint,

    required this.gray,
    required this.lightGray,
    required this.lightDustGray,

    required this.red,
    required this.green,
    required this.yellow,
    required this.white,
    required this.black,

    required this.background,
    required this.lightBackground,
  });

  final Color primary;
  final Color primaryDisabled;
  final Color primaryTint;
  final Color primaryDisabledTint;

  final Color secondary;
  final Color secondaryDisabled;
  final Color secondaryTint;
  final Color secondaryDisabledTint;

  final Color outline;
  final Color outlineDisabled;
  final Color outlineTint;
  final Color outlineDisabledTint;

  final Color ghost;
  final Color ghostDisabled;
  final Color ghostTint;
  final Color ghostDisabledTint;

  final Color destructive;
  final Color destructiveDisabled;
  final Color destructiveTint;
  final Color destructiveDisabledTint;

  final Color error;
  final Color errorTint;

  final Color gray;
  final Color lightGray;
  final Color lightDustGray;

  final Color red;
  final Color green;
  final Color yellow;
  final Color white;
  final Color black;

  final Color background;
  final Color lightBackground;

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? primary,
    Color? primaryTint,
    Color? primaryDisabled,
    Color? primaryDisabledTint,

    Color? secondary,
    Color? secondaryTint,
    Color? secondaryDisabled,
    Color? secondaryDisabledTint,

    Color? outline,
    Color? outlineTint,
    Color? outlineDisabled,
    Color? outlineDisabledTint,

    Color? ghost,
    Color? ghostTint,
    Color? ghostDisabled,
    Color? ghostDisabledTint,

    Color? destructive,
    Color? destructiveTint,
    Color? destructiveDisabled,
    Color? destructiveDisabledTint,

    Color? error,
    Color? errorTint,

    Color? gray,
    Color? lightGray,
    Color? lightDustGray,

    Color? red,
    Color? green,
    Color? yellow,
    Color? white,
    Color? black,

    Color? background,
    Color? lightBackground,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      primaryDisabled: primaryDisabled ?? this.primaryDisabled,
      primaryTint: primaryTint ?? this.primaryTint,
      primaryDisabledTint: primaryDisabledTint ?? this.primaryDisabledTint,

      secondary: secondary ?? this.secondary,
      secondaryDisabled: secondaryDisabled ?? this.secondaryDisabled,
      secondaryTint: secondaryTint ?? this.secondaryTint,
      secondaryDisabledTint:
          secondaryDisabledTint ?? this.secondaryDisabledTint,

      outline: outline ?? this.outline,
      outlineDisabled: outlineDisabled ?? this.outlineDisabled,
      outlineTint: outlineTint ?? this.outlineTint,
      outlineDisabledTint: outlineDisabledTint ?? this.outlineDisabledTint,

      ghost: ghost ?? this.ghost,
      ghostDisabled: ghostDisabled ?? this.ghostDisabled,
      ghostTint: ghostTint ?? this.ghostTint,
      ghostDisabledTint: ghostDisabledTint ?? this.ghostDisabledTint,

      destructive: destructive ?? this.destructive,
      destructiveDisabled: destructiveDisabled ?? this.destructiveDisabled,
      destructiveTint: destructiveTint ?? this.destructiveTint,
      destructiveDisabledTint:
          destructiveDisabledTint ?? this.destructiveDisabledTint,

      error: error ?? this.error,
      errorTint: errorTint ?? this.errorTint,

      gray: gray ?? this.gray,
      lightGray: lightGray ?? this.lightGray,
      lightDustGray: lightDustGray ?? this.lightDustGray,

      red: red ?? this.red,
      green: green ?? this.green,
      yellow: yellow ?? this.yellow,
      white: white ?? this.white,
      black: black ?? this.black,

      background: background ?? this.background,
      lightBackground: lightBackground ?? this.lightBackground,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) {
      return this;
    }

    return AppColorsExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDisabled: Color.lerp(primaryDisabled, other.primaryDisabled, t)!,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t)!,
      primaryDisabledTint: Color.lerp(
        primaryDisabledTint,
        other.primaryDisabledTint,
        t,
      )!,

      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryDisabled: Color.lerp(
        secondaryDisabled,
        other.secondaryDisabled,
        t,
      )!,
      secondaryTint: Color.lerp(secondaryTint, other.secondaryTint, t)!,
      secondaryDisabledTint: Color.lerp(
        secondaryDisabledTint,
        other.secondaryDisabledTint,
        t,
      )!,

      outline: Color.lerp(outline, other.outline, t)!,
      outlineDisabled: Color.lerp(outlineDisabled, other.outlineDisabled, t)!,
      outlineTint: Color.lerp(outlineTint, other.outlineTint, t)!,
      outlineDisabledTint: Color.lerp(
        outlineDisabledTint,
        other.outlineDisabledTint,
        t,
      )!,

      ghost: Color.lerp(ghost, other.ghost, t)!,
      ghostDisabled: Color.lerp(ghostDisabled, other.ghostDisabled, t)!,
      ghostTint: Color.lerp(ghostTint, other.ghostTint, t)!,
      ghostDisabledTint: Color.lerp(
        ghostDisabledTint,
        other.ghostDisabledTint,
        t,
      )!,

      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveDisabled: Color.lerp(
        destructiveDisabled,
        other.destructiveDisabled,
        t,
      )!,
      destructiveTint: Color.lerp(destructiveTint, other.destructiveTint, t)!,
      destructiveDisabledTint: Color.lerp(
        destructiveDisabledTint,
        other.destructiveDisabledTint,
        t,
      )!,

      error: Color.lerp(error, other.error, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,

      gray: Color.lerp(gray, other.gray, t)!,
      lightGray: Color.lerp(lightGray, other.lightGray, t)!,
      lightDustGray: Color.lerp(lightDustGray, other.lightDustGray, t)!,

      red: Color.lerp(red, other.red, t)!,
      green: Color.lerp(green, other.green, t)!,
      yellow: Color.lerp(yellow, other.yellow, t)!,
      white: Color.lerp(white, other.white, t)!,
      black: Color.lerp(black, other.black, t)!,

      background: Color.lerp(background, other.background, t)!,
      lightBackground: Color.lerp(lightBackground, other.lightBackground, t)!,
    );
  }
}

/// Optional. If you also want to assign colors in the `ColorScheme`.
extension ColorSchemeBuilder on AppColorsExtension {
  ColorScheme toColorScheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: primaryTint,
      secondary: secondary,
      onSecondary: secondaryTint,
      error: error,
      onError: errorTint,
      surface: lightBackground,
      onSurface: isDark ? white : black,
    );
  }
}

class ACAppTheme {
  static final light =
      ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {TargetPlatform.android: CupertinoPageTransitionsBuilder()},
        ),
      ).copyWith(
        colorScheme: _lightAppColors.toColorScheme(Brightness.light),
        extensions: [_lightAppColors],
      );

  static final _lightAppColors = AppColorsExtension(
    primary: ColorPallete.teal03,
    primaryTint: ColorPallete.white,
    primaryDisabled: ColorPallete.teal01,
    primaryDisabledTint: ColorPallete.gray05,
    secondary: ColorPallete.gray02,
    secondaryTint: ColorPallete.black,
    secondaryDisabled: ColorPallete.gray02,
    secondaryDisabledTint: ColorPallete.gray04,
    outline: ColorPallete.white,
    outlineTint: ColorPallete.black,
    outlineDisabled: ColorPallete.gray02,
    outlineDisabledTint: ColorPallete.gray04,
    ghost: ColorPallete.transparent,
    ghostTint: ColorPallete.black,
    ghostDisabled: ColorPallete.transparent,
    ghostDisabledTint: ColorPallete.gray04,
    destructive: ColorPallete.red,
    destructiveTint: ColorPallete.white,
    destructiveDisabled: ColorPallete.gray02,
    destructiveDisabledTint: ColorPallete.gray04,
    error: ColorPallete.red,
    errorTint: ColorPallete.white,
    gray: ColorPallete.gray05,
    lightGray: ColorPallete.gray03,
    lightDustGray: ColorPallete.gray02,
    red: ColorPallete.red,
    green: ColorPallete.teal03,
    yellow: ColorPallete.yellow,
    white: ColorPallete.white,
    black: ColorPallete.black,
    background: ColorPallete.white,
    lightBackground: ColorPallete.gray01,
  );

  static final dark =
      ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {TargetPlatform.android: CupertinoPageTransitionsBuilder()},
        ),
      ).copyWith(
        colorScheme: _darkAppColors.toColorScheme(Brightness.dark),
        extensions: [_darkAppColors],
      );

  static final _darkAppColors = AppColorsExtension(
    primary: ColorPallete.teal02,
    primaryTint: ColorPallete.black,
    primaryDisabled: ColorPallete.teal04,
    primaryDisabledTint: ColorPallete.gray04,
    secondary: ColorPallete.slate03,
    secondaryTint: ColorPallete.white,
    secondaryDisabled: ColorPallete.slate03,
    secondaryDisabledTint: ColorPallete.gray05,
    outline: ColorPallete.slate02,
    outlineTint: ColorPallete.white,
    outlineDisabled: ColorPallete.slate03,
    outlineDisabledTint: ColorPallete.gray05,
    ghost: ColorPallete.transparent,
    ghostTint: ColorPallete.white,
    ghostDisabled: ColorPallete.transparent,
    ghostDisabledTint: ColorPallete.gray05,
    destructive: ColorPallete.lightRed,
    destructiveTint: ColorPallete.black,
    destructiveDisabled: ColorPallete.slate03,
    destructiveDisabledTint: ColorPallete.gray05,
    error: ColorPallete.lightRed,
    errorTint: ColorPallete.black,
    gray: ColorPallete.gray04,
    lightGray: ColorPallete.slate04,
    lightDustGray: ColorPallete.slate03,
    red: ColorPallete.lightRed,
    green: ColorPallete.teal02,
    yellow: ColorPallete.yellow,
    white: ColorPallete.white,
    black: ColorPallete.black,
    background: ColorPallete.slate02,
    lightBackground: ColorPallete.slate01,
  );
}

extension ACAppThemeExtension on ThemeData {
  /// Usage example: Theme.of(context).appColors;
  AppColorsExtension get appColors =>
      extension<AppColorsExtension>() ?? ACAppTheme._lightAppColors;

  /// Main text color.
  Color get ink =>
      brightness == Brightness.dark ? appColors.white : appColors.black;
}

extension ThemeGetter on BuildContext {
  // Usage example: `context.theme`
  ThemeData get theme => Theme.of(this);
}
