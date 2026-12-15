import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_text.dart';
import '../tokens/wm_theme.dart';

enum WmTone { success, warning, error, neutral }

class WmStatusChip extends StatelessWidget {
  final String label;
  final WmTone tone;

  const WmStatusChip(this.label, {super.key, this.tone = WmTone.neutral});

  const WmStatusChip.pending({Key? key})
    : this('Pending', key: key, tone: WmTone.warning);

  const WmStatusChip.paid({Key? key})
    : this('Paid', key: key, tone: WmTone.success);

  const WmStatusChip.active({Key? key})
    : this('Active', key: key, tone: WmTone.success);

  const WmStatusChip.failed({Key? key})
    : this('Failed', key: key, tone: WmTone.error);

  const WmStatusChip.cancelled({Key? key}) : this('Cancelled', key: key);

  Color _toneColor(BuildContext context) {
    final colors = context.colors;
    switch (tone) {
      case WmTone.success:
        return colors.success;
      case WmTone.warning:
        return colors.warning;
      case WmTone.error:
        return colors.error;
      case WmTone.neutral:
        return colors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _toneColor(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WmSpacing.md,
        vertical: WmSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(WmRadius.pill),
        border: Border.all(color: color),
      ),
      child: Text(label, style: WmText.caption.copyWith(color: color)),
    );
  }
}