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
  String _document = 'passport';
  final _code = TextEditingController(text: '481');
  final _wrongCode = TextEditingController(text: '000000');

  @override
  void dispose() {
    _code.dispose();
    _wrongCode.dispose();
    super.dispose();
  }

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
              _walletButtons(),
              _cards(),
              _listRows(),
              _segmentedControl(),
              _codeInputs(),
              _stepIndicators(),
              _cameraFrames(),
              _skeletons(),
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

  Widget _walletButtons() {
    return _Section(
      title: 'Wallet buttons',
      children: [
        for (final platform in WmWalletPlatform.values)
          WmWalletButton(platform: platform, onPressed: () {}),
        const WmWalletButton(
          platform: WmWalletPlatform.google,
          onPressed: null,
        ),
      ],
    );
  }

  Widget _cards() {
    return _Section(
      title: 'Cards',
      children: [
        const WmCardFace(
          brand: 'wiremit',
          network: 'VISA',
          number: '•••• •••• •••• 4417',
          numberSemantics: 'Card ending 4417',
          holder: 'RUDO MOYO',
          expiry: '08/29',
        ),
        WmCardTile(
          name: 'Wiremit Visa',
          lastFour: '4417',
          status: const WmStatusChip('Not in wallet'),
          onTap: () {},
        ),
        const WmCardTile(
          name: 'Wiremit Visa',
          lastFour: '4417',
          detail: 'Expires 08/29',
        ),
      ],
    );
  }

  Widget _listRows() {
    return _Section(
      title: 'List rows',
      children: [
        WmListRow(
          title: 'Tariro M.',
          subtitle: 'Today, 08:12',
          leading: const Icon(Icons.north_east),
          trailing: const WmStatusChip.pending(),
          onTap: () {},
        ),
        const WmListRow(title: 'Title only'),
      ],
    );
  }

  Widget _segmentedControl() {
    return _Section(
      title: 'Segmented control',
      children: [
        WmSegmentedControl<String>(
          segments: const {
            'passport': 'Passport',
            'id': 'National ID',
            'licence': 'Licence',
          },
          selected: _document,
          onChanged: (value) => setState(() => _document = value),
        ),
      ],
    );
  }

  Widget _codeInputs() {
    return _Section(
      title: 'Code input',
      children: [
        WmCodeInput(controller: _code, label: '6-digit code'),
        WmCodeInput(
          controller: _wrongCode,
          label: '6-digit code',
          errorText: 'That code is not right. 2 tries left.',
        ),
      ],
    );
  }

  Widget _stepIndicators() {
    return const _Section(
      title: 'Step indicator',
      children: [
        WmStepIndicator(current: 1, total: 3, label: 'Identity document'),
        WmStepIndicator(current: 3, total: 3, label: 'Review'),
      ],
    );
  }

  Widget _cameraFrames() {
    return const _Section(
      title: 'Camera frames',
      children: [
        WmCameraFrame(
          shape: WmFrameShape.document,
          semanticLabel: 'Document camera preview',
        ),
        WmCameraFrame(
          shape: WmFrameShape.oval,
          semanticLabel: 'Front camera preview',
          progress: 0.6,
        ),
      ],
    );
  }

  Widget _skeletons() {
    return const _Section(
      title: 'Loading',
      children: [
        WmSkeleton(height: 96, radius: WmRadius.card),
        WmSkeleton(height: 20),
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