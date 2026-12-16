import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_practical/core/settings_store.dart';
import 'package:wiremit_practical/main.dart';
import 'package:wiremit_practical/state/app_settings.dart';
import 'package:wm_ui/wm_ui.dart';

import 'fakes.dart';

void main() {
  for (final (brightness, colors) in [
    (Brightness.light, WmColors.light),
    (Brightness.dark, WmColors.dark),
  ]) {
    testWidgets('app follows system ${brightness.name} mode', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(
        App(
          settings: AppSettings(MemorySettingsStore()),
          repository: FakeAccountRepository(),
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(Scaffold).first);
      expect(context.colors.background, colors.background);
    });
  }
}
