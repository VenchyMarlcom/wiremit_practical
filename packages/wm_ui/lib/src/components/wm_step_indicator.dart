import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_text.dart';
import '../tokens/wm_theme.dart';

class WmStepIndicator extends StatelessWidget {
  final int current; // starts at 1
  final int total;
  final String label;

  const WmStepIndicator({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  }) : assert(current >= 1 && current <= total);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var step = 1; step <= total; step++) ...[
              if (step > 1) const SizedBox(width: WmSpacing.xs),
              Expanded(
                child: _buildBar(
                  context,
                  step <= current ? colors.primary : colors.border,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: WmSpacing.sm),
        Text(
          'Step $current of $total: $label',
          style: WmText.caption.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildBar(BuildContext context, Color color) {
    return AnimatedContainer(
      duration: WmMotion.of(context),
      curve: WmMotion.curve,
      height: WmSpacing.xs,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(WmRadius.pill),
      ),
    );
  }
}