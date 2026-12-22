import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_components/ui_components.dart';

void main() {
  Future<BuildContext> pumpContext(
    WidgetTester tester, {
    Size size = const Size(400, 900),
  }) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(size: size),
        child: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );
    return captured;
  }

  group('screen size', () {
    testWidgets('screens under 800pt are small', (tester) async {
      final small = await pumpContext(tester, size: const Size(400, 799));
      expect(small.isSmallScreen(), isTrue);
      expect(small.textFontSize(FontSizeKind.commonText), 17);

      final large = await pumpContext(tester, size: const Size(400, 800));
      expect(large.isSmallScreen(), isFalse);
      expect(large.textFontSize(FontSizeKind.commonText), 22);
    });

    testWidgets('button captions scale with the screen height', (tester) async {
      final context = await pumpContext(tester, size: const Size(400, 960));

      expect(context.textFontSize(FontSizeKind.buttonCaption), 20);
    });
  });

  group('Separator', () {
    testWidgets('a horizontal separator spans the width', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 200,
              child: Separator(size: 2, backgroundColor: Colors.red),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(Separator)), const Size(200, 2));
      final container = tester.widget<Container>(find.byType(Container));
      expect(container.color, Colors.red);
    });

    testWidgets('a vertical separator has the given width', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              height: 50,
              child: Separator(size: 3, horizontal: false),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(Separator)).width, 3);
    });
  });

  group('StyledButton', () {
    Future<void> pumpButton(WidgetTester tester, StyledButton button) {
      return tester.pumpWidget(MaterialApp(home: Scaffold(body: button)));
    }

    testWidgets('an enabled button uses the enabled colors and taps', (
      tester,
    ) async {
      var taps = 0;
      await pumpButton(
        tester,
        StyledButton(
          title: 'Go',
          onTap: () => taps++,
          enableColor: Colors.blue,
          enableTintColor: Colors.white,
          disableColor: Colors.grey,
        ),
      );

      await tester.tap(find.text('Go'));

      expect(taps, 1);
      final text = tester.widget<Text>(find.text('Go'));
      expect(text.style?.color, Colors.white);
    });

    testWidgets('a disabled button falls back to the disabled tint', (
      tester,
    ) async {
      await pumpButton(tester, const StyledButton(title: 'Go'));

      final text = tester.widget<Text>(find.text('Go'));
      expect(text.style?.color, Colors.grey);
    });

    testWidgets('a loading button shows a spinner and ignores taps', (
      tester,
    ) async {
      var taps = 0;
      await pumpButton(
        tester,
        StyledButton(title: 'Go', onTap: () => taps++, loading: true),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(StyledButton));
      expect(taps, 0);
    });

    testWidgets('large buttons are 1.5 times taller', (tester) async {
      await pumpButton(
        tester,
        const StyledButton(title: 'Go', verticalPadding: 0),
      );
      final normal = tester.getSize(find.byType(StyledButton)).height;

      await pumpButton(
        tester,
        const StyledButton(
          title: 'Go',
          verticalPadding: 0,
          representation: StyledButtonRepresentationKind.large,
        ),
      );
      final large = tester.getSize(find.byType(StyledButton)).height;

      expect(large, normal * 1.5);
    });

    testWidgets('places the icon on the requested side', (tester) async {
      final icon = Image.memory(_transparentPixel, key: const Key('icon'));
      await pumpButton(
        tester,
        StyledButton(
          title: 'Go',
          icon: icon,
          iconPosition: StyledButtonIconPosition.right,
          onTap: () {},
        ),
      );

      final iconX = tester.getCenter(find.byKey(const Key('icon'))).dx;
      final textX = tester.getCenter(find.text('Go')).dx;
      expect(iconX, greaterThan(textX));
    });
  });
}

final _transparentPixel = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);
