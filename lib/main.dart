import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import 'core/device_auth.dart';
import 'core/settings_store.dart';
import 'data/mock_account_repository.dart';
import 'domain/account_repository.dart';
import 'features/home/home_shell.dart';
import 'state/account_controller.dart';
import 'state/app_settings.dart';
import 'state/debug_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings(const SecureSettingsStore());
  await settings.restore();
  runApp(App(settings: settings));
}

class App extends StatelessWidget {
  const App({
    super.key,
    required this.settings,
    this.repository,
    this.deviceAuth = const LocalDeviceAuth(),
  });

  final AppSettings settings;

  /// Tests pass their own. The app uses the mock.
  final AccountRepository? repository;
  final DeviceAuth deviceAuth;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => DebugOptions()),
        Provider<DeviceAuth>.value(value: deviceAuth),
        ChangeNotifierProvider(
          create: (context) {
            final debug = context.read<DebugOptions>();
            return AccountController(
              repository ??
                  MockAccountRepository(shouldFail: () => debug.failDashboard),
            )..load();
          },
        ),
      ],
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'Wallet',
          debugShowCheckedModeBanner: false,
          theme: WmTheme.light,
          darkTheme: WmTheme.dark,
          themeMode: context.select<AppSettings, ThemeMode>((s) => s.themeMode),
          home: const HomeShell(),
        ),
      ),
    );
  }
}
