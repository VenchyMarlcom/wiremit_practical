import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    this.children = const [],
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Column(
          children: [
            Icon(icon, size: WmSpacing.xxl * 2, color: color),
            const SizedBox(height: WmSpacing.lg),
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: WmText.title,
              ),
            ),
            const SizedBox(height: WmSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WmText.body.copyWith(color: context.colors.textSecondary),
            ),
            const SizedBox(height: WmSpacing.xl),
            ...children,
          ],
        ),
      ),
    );
  }
}
