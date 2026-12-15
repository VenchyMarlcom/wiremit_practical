import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_practical/features/gallery/gallery_screen.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('every component fits a 360 wide phone at ${scale}x text', (
      tester,
    ) async {
      // Very tall, so the list builds every component at once.
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 8000);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(theme: WmTheme.light, home: const GalleryScreen()),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(WmSkeleton), findsWidgets);
    });
  }
}
