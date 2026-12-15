import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_text.dart';
import '../tokens/wm_theme.dart';

// OTP boxes. The boxes are only drawn, the real input is one invisible
// TextField on top. That way paste and SMS autofill just work.
class WmCodeInput extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final int length;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onCompleted;

  const WmCodeInput({
    super.key,
    required this.controller,
    required this.label,
    this.length = 6,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.onCompleted,
  });

  @override
  State<WmCodeInput> createState() => _WmCodeInputState();
}

class _WmCodeInputState extends State<WmCodeInput> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final error = widget.errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // already read out by the text field
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: WmText.caption.copyWith(color: colors.textSecondary),
          ),
        ),
        const SizedBox(height: WmSpacing.sm),
        Stack(
          children: [
            ExcludeSemantics(
              child: ListenableBuilder(
                listenable: Listenable.merge([widget.controller, _focusNode]),
                builder: (context, _) => Row(
                  children: [
                    for (var i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: WmSpacing.sm),
                      Expanded(child: _buildBox(context, i)),
                    ],
                  ],
                ),
              ),
            ),
            Positioned.fill(child: _buildInput()),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: WmSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: WmText.caption.copyWith(color: colors.error),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInput() {
    return Semantics(
      label: widget.label,
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        onChanged: _onChanged,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(widget.length),
        ],
        // fill the whole stack so tapping any box focuses it
        expands: true,
        maxLines: null,
        showCursor: false,
        style: WmText.caption.copyWith(color: Colors.transparent),
        decoration: const InputDecoration.collapsed(hintText: ''),
      ),
    );
  }

  Widget _buildBox(BuildContext context, int index) {
    final colors = context.colors;
    final code = widget.controller.text;
    final filled = index < code.length;

    var border = filled ? colors.textPrimary : colors.textSecondary;
    if (widget.errorText != null) {
      border = colors.error;
    } else if (_focusNode.hasFocus && index == code.length) {
      border = colors.primary;
    }

    return AnimatedContainer(
      duration: WmMotion.of(context),
      curve: WmMotion.curve,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(WmRadius.input),
        border: Border.all(color: border, width: 1.5),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(filled ? code[index] : '', style: WmText.title),
      ),
    );
  }
}