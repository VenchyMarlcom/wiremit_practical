import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wallet',
      debugShowCheckedModeBanner: false,
      theme: WmTheme.light,
      darkTheme: WmTheme.dark,
      themeMode: ThemeMode.system,
      home: const TokenPreview(),
    );
  }
}

// For me to check my tokens before going forward
class TokenPreview extends StatelessWidget {
  const TokenPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(WmSpacing.screen),
          children: [
            const Text('USD 1,240.50', style: WmText.display),
            const SizedBox(height: WmSpacing.sm),
            const Text('Screen title', style: WmText.title),
            const Text('Section heading', style: WmText.heading),
            const Text('Body text', style: WmText.body),
            Text('Caption', style: WmText.caption.copyWith(color: c.textSecondary)),
            const SizedBox(height: WmSpacing.xl),
            Text('Primary', style: WmText.button.copyWith(color: c.primary)),
            Text('Success', style: WmText.button.copyWith(color: c.success)),
            Text('Warning', style: WmText.button.copyWith(color: c.warning)),
            Text('Error', style: WmText.button.copyWith(color: c.error)),
          ],
        ),
      ),
    );
  }
}