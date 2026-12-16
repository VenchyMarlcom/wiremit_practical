import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: WmSpacing.xxl * 2,
              color: c.textSecondary,
            ),
            const SizedBox(height: WmSpacing.lg),
            Semantics(
              liveRegion: true,
              child: const Text(
                "We couldn't load your account",
                textAlign: TextAlign.center,
                style: WmText.title,
              ),
            ),
            const SizedBox(height: WmSpacing.sm),
            Text(
              'Your money is safe. Check your connection and try again.',
              textAlign: TextAlign.center,
              style: WmText.body.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: WmSpacing.xl),
            WmButton(label: 'Try again', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
