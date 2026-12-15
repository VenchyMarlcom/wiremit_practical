
import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_text.dart';
import '../tokens/wm_theme.dart';

enum WmButtonVariant { primary, secondary, text }

class WmButton extends StatefulWidget {
  const WmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WmButtonVariant.primary,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final WmButtonVariant variant;
  final IconData? icon;
  final bool loading;

  @override
  State<WmButton> createState() => _WmButtonState();
}

class _WmButtonState extends State<WmButton> {
  static const _borderWidth = 1.5;

  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final canTap = widget.onPressed != null && !widget.loading;
    final isActive = widget.onPressed != null || widget.loading;
    final isPressed = _pressed && canTap;
    final isPrimary = widget.variant == WmButtonVariant.primary;
    final isSecondary = widget.variant == WmButtonVariant.secondary;

    final backgroundColor = switch (widget.variant) {
      WmButtonVariant.primary => !isActive
          ? colors.border
          : isPressed
              ? colors.primaryPressed
              : colors.primary,
      WmButtonVariant.secondary || WmButtonVariant.text =>
        isPressed ? colors.border : Colors.transparent,
    };

    final foregroundColor = !isActive
        ? colors.textSecondary
        : isPrimary
            ? colors.onPrimary
            : colors.primary;

    final radius = BorderRadius.circular(WmRadius.pill);

    return Semantics(
      button: true,
      enabled: canTap,
      child: AnimatedContainer(
        duration: WmMotion.of(context),
        curve: WmMotion.curve,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: radius,
          border: isSecondary
              ? Border.all(
                  color: isActive ? colors.primary : colors.border,
                  width: _borderWidth,
                )
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: canTap ? widget.onPressed : null,
            onHighlightChanged: (value) {
              if (_pressed != value) {
                setState(() => _pressed = value);
              }
            },
            borderRadius: radius,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            child: ConstrainedBox(
              // Account for the border so the button stays 52 high.
              constraints: BoxConstraints(
                minHeight: WmSize.button -
                    (isSecondary ? _borderWidth * 2 : 0),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.xl,
                  vertical: WmSpacing.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.loading) ...[
                      _LoadingMark(color: foregroundColor),
                      const SizedBox(width: WmSpacing.sm),
                    ] else if (widget.icon != null) ...[
                      Icon(
                        widget.icon,
                        size: WmSize.icon,
                        color: foregroundColor,
                      ),
                      const SizedBox(width: WmSpacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: WmText.button.copyWith(
                          color: foregroundColor,
                        ),
                        semanticsLabel: widget.loading
                            ? '${widget.label}, loading'
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingMark extends StatelessWidget {
  const _LoadingMark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Icon(
        Icons.hourglass_empty,
        size: WmSize.icon,
        color: color,
      );
    }

    return SizedBox.square(
      dimension: WmSpacing.lg,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: color,
      ),
    );
  }
}
