import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_styleguide/src/color/colors.dart';

void main() {
  group('ACAppTheme', () {
    test('light theme carries the light palette', () {
      final theme = ACAppTheme.light;
      final colors = theme.appColors;

      expect(theme.brightness, Brightness.light);
      expect(colors.primary, ColorPallete.teal03);
      expect(colors.background, ColorPallete.white);
      expect(theme.colorScheme.primary, ColorPallete.teal03);
      expect(theme.colorScheme.onSurface, ColorPallete.black);
    });

    test('dark theme carries the dark palette', () {
      final theme = ACAppTheme.dark;
      final colors = theme.appColors;

      expect(theme.brightness, Brightness.dark);
      expect(colors.primary, ColorPallete.teal02);
      expect(colors.background, ColorPallete.slate02);
      expect(colors.green, ColorPallete.teal02);
      expect(theme.colorScheme.brightness, Brightness.dark);
      expect(theme.colorScheme.onSurface, ColorPallete.white);
      expect(theme.colorScheme.primary, colors.primary);
      expect(theme.colorScheme.onPrimary, colors.primaryTint);
      expect(theme.colorScheme.secondary, colors.secondary);
      expect(theme.colorScheme.surface, colors.lightBackground);
    });

    test('a theme without the extension falls back to the light palette', () {
      expect(ThemeData().appColors.primary, ColorPallete.teal03);
    });
  });

  group('AppColorsExtension', () {
    test('copyWith replaces only the given colors', () {
      final light = ACAppTheme.light.appColors;

      final copy =
          light.copyWith(primary: ColorPallete.red) as AppColorsExtension;

      expect(copy.primary, ColorPallete.red);
      expect(copy.secondary, light.secondary);
    });

    test('lerp interpolates towards the other palette', () {
      final light = ACAppTheme.light.appColors;
      final dark = ACAppTheme.dark.appColors;

      final start = light.lerp(dark, 0) as AppColorsExtension;
      final end = light.lerp(dark, 1) as AppColorsExtension;

      expect(start.primary, light.primary);
      expect(end.primary, dark.primary);
      expect(light.lerp(null, .5), same(light));
    });
  });

  group('ACAppButtonStyle', () {
    Future<BuildContext> pumpContext(WidgetTester tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        MaterialApp(
          theme: ACAppTheme.light,
          home: Builder(
            builder: (context) {
              captured = context;
              return const SizedBox();
            },
          ),
        ),
      );
      return captured;
    }

    testWidgets('resolves enabled and disabled colors from the theme', (
      tester,
    ) async {
      final context = await pumpContext(tester);
      final colors = ACAppTheme.light.appColors;

      expect(ACAppButtonStyle.primary.enableColor(context), colors.primary);
      expect(
        ACAppButtonStyle.primary.disableColor(context),
        colors.primaryDisabled,
      );
      expect(
        ACAppButtonStyle.destructive.enableTintColor(context),
        colors.destructiveTint,
      );
      expect(
        ACAppButtonStyle.outline.disableTintColor(context),
        colors.outlineDisabledTint,
      );
    });

    testWidgets('only outline draws a border and none has a shadow', (
      tester,
    ) async {
      final context = await pumpContext(tester);

      for (final style in ACAppButtonStyle.values) {
        expect(
          style.borderWidth(context),
          style == ACAppButtonStyle.outline ? 1.0 : 0.0,
        );
        expect(style.enableShadow(context), isFalse);
        expect(style.cornerRadius(context), 10.0);
      }
      expect(
        ACAppButtonStyle.ghost.borderColor(context),
        ColorPallete.transparent,
      );
    });
  });
}
