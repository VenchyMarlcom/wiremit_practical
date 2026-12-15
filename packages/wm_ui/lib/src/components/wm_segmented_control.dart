import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_text.dart';
import '../tokens/wm_theme.dart';
import '../utils/text_scale.dart';

class WmSegmentedControl<T> extends StatelessWidget {
  final Map<T, String> segments; // value -> label
  final T selected;
  final ValueChanged<T> onChanged;

  const WmSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // labels don't fit side by side with large text
    final vertical = context.hasLargeText;
    final radius = BorderRadius.circular(
      vertical ? WmRadius.card : WmRadius.pill,
    );

    final items = segments.entries.map((entry) {
      return _Segment(
        label: entry.value,
        selected: entry.key == selected,
        radius: radius,
        onTap: () => onChanged(entry.key),
      );
    }).toList();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: radius,
        border: Border.all(color: colors.border),
      ),
      child: vertical
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            )
          : Row(children: [for (final item in items) Expanded(child: item)]),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final BorderRadius radius;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.selected,
    required this.radius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: AnimatedContainer(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          decoration: BoxDecoration(
            // not Colors.transparent, that's black and looks dirty mid-fade
            color: colors.primary.withValues(alpha: selected ? 1 : 0),
            borderRadius: radius,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: _buildLabel(
                selected ? colors.onPrimary : colors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(Color color) {
    return Container(
      constraints: const BoxConstraints(minHeight: WmSize.touchTarget),
      padding: const EdgeInsets.all(WmSpacing.sm),
      child: Center(
        heightFactor: 1,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: WmText.caption.copyWith(color: color),
        ),
      ),
    );
  }
}