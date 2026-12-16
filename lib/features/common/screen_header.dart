import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';


class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: WmSpacing.sm),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: WmText.heading),
          ),
        ),
      ],
    );
  }
}
