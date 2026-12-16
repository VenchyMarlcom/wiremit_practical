import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  Future<void> checkChips(
    WidgetTester tester,
    ThemeData theme,
    String file,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: Key('chips'),
              child: Wrap(
                children: [
                  WmStatusChip.pending(),
                  WmStatusChip.paid(),
                  WmStatusChip.failed(),
                  WmStatusChip.cancelled(),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      find.byKey(const Key('chips')),
      matchesGoldenFile('goldens/$file.png'),
    );
  }

  testWidgets('status chips in light', (tester) async {
    await checkChips(tester, WmTheme.light, 'status_chip_light');
  });

  testWidgets('status chips in dark', (tester) async {
    await checkChips(tester, WmTheme.dark, 'status_chip_dark');
  });
}