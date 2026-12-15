import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_text.dart';
import '../tokens/wm_theme.dart';
import 'wm_list_row.dart';

class WmCardTile extends StatelessWidget {
  final String name;
  final String lastFour;
  final String? detail; // e.g. "Expires 08/29"
  final Widget? status;
  final VoidCallback? onTap;

  const WmCardTile({
    super.key,
    required this.name,
    required this.lastFour,
    this.detail,
    this.status,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final digits = detail == null ? lastFour : '$lastFour · $detail';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.md,
          vertical: WmSpacing.xs,
        ),
        child: WmListRow(
          leading: _thumbnail(colors.primary),
          title: name,
          subtitle: '•••• $digits',
          subtitleSemantics: 'Ending $digits',
          trailing: status,
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _thumbnail(Color color) {
    return Container(
      width: 48,
      height: 32,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(WmSpacing.xs),
      ),
    );
  }
}

// Doesn't mask anything itself, the screen passes in whatever number
// should be visible.
class WmCardFace extends StatelessWidget {
  final String brand;
  final String network;
  final String number;
  final String numberSemantics;
  final String holder;
  final String expiry;

  const WmCardFace({
    super.key,
    required this.brand,
    required this.network,
    required this.number,
    required this.numberSemantics,
    required this.holder,
    required this.expiry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final caption = WmText.caption.copyWith(color: colors.onPrimary);

    return LayoutBuilder(
      builder: (context, constraints) => Container(
        // 1.586 is the ratio of a real bank card. minHeight and not
        // AspectRatio so it can still grow with large text
        constraints: BoxConstraints(minHeight: constraints.maxWidth / 1.586),
        padding: const EdgeInsets.all(WmSpacing.lg),
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(WmRadius.card),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _row(
              Text(
                brand,
                style: WmText.heading.copyWith(color: colors.onPrimary),
              ),
              Text(network, style: caption),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: WmSpacing.lg),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  number,
                  semanticsLabel: numberSemantics,
                  style: WmText.title.copyWith(color: colors.onPrimary),
                ),
              ),
            ),
            _row(
              Text(holder, style: caption),
              Text(expiry, semanticsLabel: 'Expires $expiry', style: caption),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(Widget left, Widget right) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: left),
        const SizedBox(width: WmSpacing.sm),
        Flexible(child: right),
      ],
    );
  }
}