import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_practical/core/settings_store.dart';
import 'package:wiremit_practical/main.dart';
import 'package:wiremit_practical/state/app_settings.dart';
import 'package:wm_ui/wm_ui.dart';
import 'fakes.dart';

void main() {
  late MemorySettingsStore store;
  late FakeAccountRepository repository;

  setUp(() {
    store = MemorySettingsStore();
    repository = FakeAccountRepository();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      App(settings: AppSettings(store), repository: repository),
    );
    await tester.pumpAndSettle();
  }

  Finder balance({required bool hidden}) => find.byWidgetPredicate(
    (widget) =>
        widget is WmAmount &&
        widget.text == 'USD 1,240.50' &&
        widget.hidden == hidden,
  );

  testWidgets('shows the balance, card and recent activity', (tester) async {
    await pumpApp(tester);

    expect(find.text('Rudo'), findsOneWidget);
    expect(balance(hidden: false), findsOneWidget);
    expect(find.text('Wiremit Visa'), findsOneWidget);
    expect(find.text('Not in wallet'), findsOneWidget);
  });

  testWidgets('shows an error, then recovers on retry', (tester) async {
    repository.fail = true;
    await pumpApp(tester);
    expect(find.text("We couldn't load your account"), findsOneWidget);

    repository.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Rudo'), findsOneWidget);
  });

  testWidgets('hides the balance and remembers the choice', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pumpAndSettle();
    expect(balance(hidden: true), findsOneWidget);

    final reopened = AppSettings(store);
    await reopened.restore();
    expect(reopened.hideBalance, isTrue);
  });

  testWidgets('fits a 360 wide phone at 200% text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 3000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester);

    expect(tester.takeException(), isNull);
  });
}
