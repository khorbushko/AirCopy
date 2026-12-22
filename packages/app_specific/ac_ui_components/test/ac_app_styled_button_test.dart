import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_ui_components/ac_ui_components.dart';

void main() {
  Future<void> pumpButton(
    WidgetTester tester, {
    ACAppButtonStyle style = ACAppButtonStyle.primary,
    VoidCallback? onTap,
    bool loading = false,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: ACAppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => ACAppStyledButton.styled(
              style: style,
              context: context,
              title: 'Save',
              onTap: onTap,
              loading: loading,
            ),
          ),
        ),
      ),
    );
  }

  Material buttonMaterial(WidgetTester tester) => tester.widget<Material>(
    find.descendant(
      of: find.byType(ACAppStyledButton),
      matching: find.byType(Material),
    ),
  );

  testWidgets('renders the title with the style colors and taps', (
    tester,
  ) async {
    var taps = 0;
    await pumpButton(tester, onTap: () => taps++);

    await tester.tap(find.text('Save'));

    expect(taps, 1);
    final colors = ACAppTheme.light.appColors;
    expect(buttonMaterial(tester).color, colors.primary);
    expect(buttonMaterial(tester).elevation, 0);
    final text = tester.widget<Text>(find.text('Save'));
    expect(text.style?.color, colors.primaryTint);
  });

  testWidgets('without a callback it uses the disabled colors', (tester) async {
    await pumpButton(tester);

    final colors = ACAppTheme.light.appColors;
    expect(buttonMaterial(tester).color, colors.primaryDisabled);
    expect(buttonMaterial(tester).elevation, 0);
    final text = tester.widget<Text>(find.text('Save'));
    expect(text.style?.color, colors.primaryDisabledTint);
  });

  testWidgets('while loading it shows a spinner and ignores taps', (
    tester,
  ) async {
    var taps = 0;
    await pumpButton(tester, onTap: () => taps++, loading: true);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.byType(ACAppStyledButton));
    expect(taps, 0);
  });

  testWidgets('the outline style draws a border', (tester) async {
    await pumpButton(tester, style: ACAppButtonStyle.outline, onTap: () {});

    final shape = buttonMaterial(tester).shape! as RoundedRectangleBorder;
    expect(shape.side.width, 1);
    expect(shape.side.color, ACAppTheme.light.appColors.lightGray);
  });
}
