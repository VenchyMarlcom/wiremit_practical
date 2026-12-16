import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_practical/core/settings_store.dart';
import 'package:wiremit_practical/main.dart';
import 'package:wiremit_practical/state/app_settings.dart';
import 'package:wiremit_practical/state/liveness_controller.dart';

import 'fakes.dart';

void main() {
  // testWidgets gives us a fake clock, so these run instantly.
  group('LivenessController', () {
    LivenessController start(LivenessResult result) {
      final controller = LivenessController(result: result)..start();
      addTearDown(controller.dispose);
      return controller;
    }

    testWidgets('passes after every check is held', (tester) async {
      final controller = start(LivenessResult.pass);
      expect(controller.checks.toSet(), LivenessCheck.values.toSet());

      for (var i = 0; i < LivenessCheck.values.length; i++) {
        expect(controller.status, LivenessStatus.running);
        await tester.pump(LivenessController.holdFor);
      }

      expect(controller.status, LivenessStatus.passed);
      expect(controller.progress, 1);
    });

    testWidgets('fails when a check is not matched', (tester) async {
      final controller = start(LivenessResult.fail);
      await tester.pump(LivenessController.holdFor);
      await tester.pump(LivenessController.holdFor);

      expect(controller.status, LivenessStatus.failed);
    });

    testWidgets('times out when a check takes too long', (tester) async {
      final controller = start(LivenessResult.timeout);
      await tester.pump(LivenessController.holdFor);
      expect(controller.status, LivenessStatus.running);
      await tester.pump(LivenessController.timeLimit);

      expect(controller.status, LivenessStatus.timedOut);
    });
  });

  testWidgets('flow B ends with the identity in review', (tester) async {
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

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this photo'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start check'));
    for (var i = 0; i < LivenessCheck.values.length; i++) {
      await tester.pump(LivenessController.holdFor);
    }
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Submitted'), findsOneWidget);

    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();
    expect(find.text('In review'), findsOneWidget);
  });
}
