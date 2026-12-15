import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      MaterialApp(
        theme: WmTheme.light,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('code input strips non-digits and completes at 6', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? result;

    await pump(
      tester,
      WmCodeInput(
        controller: controller,
        label: 'Code',
        onCompleted: (code) => result = code,
      ),
    );
    final field = find.byType(TextField);

    await tester.enterText(field, '48a1');
    expect(controller.text, '481');
    expect(result, isNull);

    // too long, should get cut to 6
    await tester.enterText(field, '48159267');
    expect(controller.text, '481592');
    expect(result, '481592');
  });

  testWidgets('tapping a segment returns its value', (tester) async {
    String? picked;

    await pump(
      tester,
      WmSegmentedControl(
        segments: const {'passport': 'Passport', 'id': 'National ID'},
        selected: 'passport',
        onChanged: (value) => picked = value,
      ),
    );

    await tester.tap(find.text('National ID'));
    expect(picked, 'id');
  });
}