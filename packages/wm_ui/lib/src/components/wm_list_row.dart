import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_text.dart';
import '../tokens/wm_theme.dart';
import '../utils/text_scale.dart';

class WmListRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  // for subtitles that read badly out loud, like "•••• 4417"
  final String? subtitleSemantics;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  const WmListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleSemantics,
    this.leading,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: WmSize.touchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: WmSpacing.sm),
        child: _buildContent(context),
      ),
    );

    if (onTap == null) return content;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final leading = this.leading;
    final trailing = this.trailing;
    final subtitle = this.subtitle;

    // with large text there's no room on the right, so trailing goes
    // under the subtitle
    final trailingBelow = context.hasLargeText;

    return Row(
      children: [
        if (leading != null) ...[
          leading,
          const SizedBox(width: WmSpacing.md),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: WmText.body),
              if (subtitle != null)
                Text(
                  subtitle,
                  semanticsLabel: subtitleSemantics,
                  style: WmText.caption.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              if (trailing != null && trailingBelow)
                Padding(
                  padding: const EdgeInsets.only(top: WmSpacing.xs),
                  child: trailing,
                ),
            ],
          ),
        ),
        if (trailing != null && !trailingBelow) ...[
          const SizedBox(width: WmSpacing.md),
          trailing,
        ],
      ],
    );
  }
}