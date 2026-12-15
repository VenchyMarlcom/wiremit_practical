import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  // null = follow the system theme
  bool? _darkOverride;

  @override
  Widget build(BuildContext context) {
    final systemDark = Theme.of(context).brightness == Brightness.dark;
    final isDark = _darkOverride ?? systemDark;

    return Theme(
      data: isDark ? WmTheme.dark : WmTheme.light,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(WmSpacing.screen),
            children: [
              const Text('Components', style: WmText.title),
              const SizedBox(height: WmSpacing.lg),
              WmButton(
                label: isDark ? 'Switch to light' : 'Switch to dark',
                variant: WmButtonVariant.secondary,
                onPressed: () => setState(() => _darkOverride = !isDark),
              ),
              _amounts(),
              _buttons(),
              _chips(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _amounts() {
    return const _Section(
      title: 'Amount',
      children: [
        WmAmount('USD 1,111.11'),
        WmAmount('USD 4,444.44'),
        WmAmount('USD 1,240.50', hidden: true),
      ],
    );
  }

  Widget _buttons() {
    return _Section(
      title: 'Buttons',
      children: [
        WmButton(label: 'Primary', onPressed: () {}),
        const WmButton(label: 'Primary disabled', onPressed: null),
        WmButton(label: 'Primary', loading: true, onPressed: () {}),
        WmButton(
          label: 'Secondary',
          variant: WmButtonVariant.secondary,
          onPressed: () {},
        ),
        const WmButton(
          label: 'Secondary disabled',
          variant: WmButtonVariant.secondary,
          onPressed: null,
        ),
        WmButton(
          label: 'Text button',
          variant: WmButtonVariant.text,
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _chips() {
    return const _Section(
      title: 'Status chips',
      children: [
        Wrap(
          spacing: WmSpacing.sm,
          runSpacing: WmSpacing.sm,
          children: [
            WmStatusChip.pending(),
            WmStatusChip.paid(),
            WmStatusChip.active(),
            WmStatusChip.failed(),
            WmStatusChip.cancelled(),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: WmSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: WmText.heading),
          ...children.map(
            (child) => Padding(
              padding: const EdgeInsets.only(top: WmSpacing.md),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}