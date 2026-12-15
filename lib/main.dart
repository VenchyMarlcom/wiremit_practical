import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'features/gallery/gallery_screen.dart';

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
      home: const  GalleryScreen(),
    );
  }
}

