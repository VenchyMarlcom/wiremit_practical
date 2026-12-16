import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_practical/core/settings_store.dart';
import 'package:wiremit_practical/main.dart';
import 'package:wiremit_practical/state/add_card_controller.dart';
import 'package:wiremit_practical/state/app_settings.dart';

import 'fakes.dart';

void main() {
  group('AddCardController', () {
    var added = 0;

    AddCardController create({bool eligible = true}) {
      added = 0;
      final controller = AddCardController(
        isEligible: eligible,
        onAdded: () => added++,
        delay: Duration.zero,
      );
      addTearDown(controller.dispose);
      return controller;
    }

    test('adds the card with any other code', () async {
      final controller = create();
      await controller.submit('481592');

      expect(controller.step, AddCardStep.added);
      expect(added, 1);
    });

    test('stops after three wrong codes', () async {
      final controller = create();
      await controller.submit('000000');
      expect(controller.step, AddCardStep.confirm);
      expect(controller.error, contains('2 tries left'));

      await controller.submit('000000');
      await controller.submit('000000');
      expect(controller.step, AddCardStep.tooManyTries);
      expect(added, 0);
    });

    test('rejects a card that is not eligible', () async {
      final controller = create(eligible: false);
      await controller.submit('481592');

      expect(controller.step, AddCardStep.notEligible);
      expect(added, 0);
    });
  });

  testWidgets('flow A adds the card and updates the dashboard', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      App(
        settings: AppSettings(MemorySettingsStore()),
        repository: FakeAccountRepository(),
        deviceAuth: const FakeDeviceAuth(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Manage'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show details'));
    await tester.pumpAndSettle();
    expect(find.text('4000 0000 0000 4417'), findsOneWidget);
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('4000 0000 0000 4417'), findsNothing);

    await tester.tap(find.text('Add to Google Wallet'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '481592');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Verify and add card'));
    await tester.pumpAndSettle();
    expect(find.text('Card added'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Add to Google Wallet'), findsNothing);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('In Google Wallet'), findsOneWidget);
  });
}
