
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../tokens/wm_text.dart';
import '../tokens/wm_theme.dart';

class WmAmount extends StatelessWidget {
  const WmAmount(
    this.text, {
    super.key,
    this.style = WmText.display,
    this.color,
    this.hidden = false,
  });

  final String text;
  final TextStyle style;
  final Color? color;
  final bool hidden;

  static const _digits = '0123456789';
  static final _digitWidths = <String, double>{};

  static Map<String, double> _getDigitWidths(TextStyle style) {
    final fontStyle = style.copyWith(
      fontFeatures: const [FontFeature.disable('kern')],
    );

    final key = '${fontStyle.fontFamily}_${fontStyle.fontWeight}';

    if (_digitWidths.containsKey(key)) {
      return _digitWidths;
    }

    const size = 1000.0;
    final widths = <String, double>{};

    for (final digit in _digits.split('')) {
      final painter = TextPainter(
        text: TextSpan(
          text: digit,
          style: fontStyle.copyWith(fontSize: size),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      widths[digit] = painter.width / size;
      painter.dispose();
    }

    _digitWidths.addAll(widths);
    return _digitWidths;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedStyle = DefaultTextStyle.of(context).style.merge(style).copyWith(
      color: color ?? context.colors.textPrimary,
      fontFeatures: const [FontFeature.disable('kern')],
    );

    final fontSize = MediaQuery.textScalerOf(context)
        .scale(resolvedStyle.fontSize ?? 14);

    final widths = _getDigitWidths(resolvedStyle);
    final widestDigit = widths.values.reduce(max);

    final value = hidden ? '••••••' : text;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text.rich(
        TextSpan(
          children: [
            for (final char in value.split(''))
              TextSpan(
                text: char,
                style: widths.containsKey(char)
                    ? TextStyle(
                        letterSpacing:
                            (widestDigit - widths[char]!) * fontSize,
                      )
                    : null,
              ),
          ],
        ),
        style: resolvedStyle,
        maxLines: 1,
        softWrap: false,
        semanticsLabel: hidden ? 'Amount hidden' : text,
      ),
    );
  }
}
