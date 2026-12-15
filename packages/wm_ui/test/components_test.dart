import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
  double width = 360,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: WmTheme.light,
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    // flutter_test swaps in a placeholder font, which breaks the width checks
    final bytes = File('fonts/Poppins-SemiBold.ttf').readAsBytesSync();
    final loader = FontLoader('packages/wm_ui/Poppins');
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  });

  group('WmAmount', () {
    testWidgets('digits are all the same width', (tester) async {
      await pumpApp(tester, const WmAmount('1,111.11'));
      final onesWidth = tester.getSize(find.byType(WmAmount)).width;

      await pumpApp(tester, const WmAmount('4,444.44'));
      final foursWidth = tester.getSize(find.byType(WmAmount)).width;

      expect(onesWidth, closeTo(foursWidth, 0.5));
    });

    testWidgets('hidden amount is not shown', (tester) async {
      await pumpApp(tester, const WmAmount('USD 1.00', hidden: true));

      expect(find.textContaining('1.00', findRichText: true), findsNothing);
      expect(find.bySemanticsLabel('Amount hidden'), findsOneWidget);
    });
  });

  group('WmButton', () {
    final button = find.byType(WmButton);

    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        WmButton(label: 'Submit', onPressed: () => taps++),
      );

      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('does nothing when tapped while loading', (tester) async {
      var taps = 0;
      await pumpApp(
        tester,
        WmButton(label: 'Submit', loading: true, onPressed: () => taps++),
      );

      await tester.tap(button);
      // pumpAndSettle would time out here because of the spinner
      await tester.pump();

      expect(taps, 0);
    });

    for (final variant in WmButtonVariant.values) {
      testWidgets('${variant.name} button has the right height', (
        tester,
      ) async {
        await pumpApp(
          tester,
          WmButton(label: 'Submit', variant: variant, onPressed: () {}),
        );

        expect(tester.getSize(button).height, WmSize.button);
      });
    }

    testWidgets('long label wraps at 2x text scale', (tester) async {
      await pumpApp(
        tester,
        WmButton(label: 'Verify and add card', onPressed: () {}),
        textScale: 2,
        width: 200,
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(button).height, greaterThan(WmSize.button));
    });
  });
}