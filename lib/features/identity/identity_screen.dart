import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../domain/models.dart';
import '../../state/account_controller.dart';
import '../common/result_view.dart';
import '../common/screen_header.dart';
import 'liveness_view.dart';

enum _Step { document, liveness, review, submitted }

enum _Document {
  passport('Passport', 'Fit the photo page inside the frame'),
  nationalId('National ID', 'Fit the front of your ID inside the frame'),
  licence('Licence', 'Fit the front of your licence inside the frame');

  const _Document(this.label, this.instruction);

  final String label;
  final String instruction;
}

/// Flow B. The camera is a placeholder, so no photo is taken or stored.
class IdentityScreen extends StatefulWidget {
  const IdentityScreen({super.key});

  @override
  State<IdentityScreen> createState() => _IdentityScreenState();
}

class _IdentityScreenState extends State<IdentityScreen> {
  _Step _step = _Step.document;
  _Document _document = _Document.passport;
  bool _captured = false;
  bool _confirmed = false;
  bool _submitting = false;

  void _goTo(_Step step) => setState(() => _step = step);

  void _retakeDocument() => setState(() {
    _captured = false;
    _step = _Step.document;
  });

  Future<void> _submit() async {
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    context.read<AccountController>().setIdentity(IdentityStatus.inReview);
    _goTo(_Step.submitted);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back goes to the previous step, and only leaves from the first or last.
      canPop: _step == _Step.document || _step == _Step.submitted,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_submitting) _goTo(_Step.values[_step.index - 1]);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(WmSpacing.sm),
                child: ScreenHeader(switch (_step) {
                  _Step.liveness => 'Selfie check',
                  _Step.review => 'Check your photos',
                  _ => 'Verify identity',
                }),
              ),
              Expanded(
                child: switch (_step) {
                  _Step.document => _documentStep(),
                  _Step.liveness => LivenessView(
                    onPassed: () => _goTo(_Step.review),
                  ),
                  _Step.review => _reviewStep(),
                  _Step.submitted => _submittedStep(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _documentStep() {
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.all(WmSpacing.screen),
      children: [
        const WmStepIndicator(current: 1, total: 3, label: 'Identity document'),
        const SizedBox(height: WmSpacing.lg),
        WmSegmentedControl<_Document>(
          segments: {for (final type in _Document.values) type: type.label},
          selected: _document,
          onChanged: (value) => setState(() {
            _document = value;
            _captured = false;
          }),
        ),
        const SizedBox(height: WmSpacing.lg),
        WmCameraFrame(
          shape: WmFrameShape.document,
          semanticLabel: _captured
              ? '${_document.label} photo taken'
              : 'Camera preview. ${_document.instruction}',
          preview: _captured
              ? ColoredBox(
                  color: c.surface,
                  child: Center(
                    child: Icon(
                      Icons.check_circle_outline,
                      size: WmSpacing.xxl * 2,
                      color: c.success,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: WmSpacing.md),
        Semantics(
          liveRegion: true,
          child: Text(
            _captured
                ? 'Is everything sharp and easy to read?'
                : _document.instruction,
            textAlign: TextAlign.center,
            style: WmText.body,
          ),
        ),
        const SizedBox(height: WmSpacing.md),
        const Wrap(
          alignment: WrapAlignment.center,
          spacing: WmSpacing.sm,
          runSpacing: WmSpacing.sm,
          children: [
            WmStatusChip('No glare'),
            WmStatusChip('All corners visible'),
            WmStatusChip('In focus'),
          ],
        ),
        const SizedBox(height: WmSpacing.xl),
        if (_captured) ...[
          WmButton(
            label: 'Use this photo',
            onPressed: () => _goTo(_Step.liveness),
          ),
          WmButton(
            label: 'Retake',
            variant: WmButtonVariant.text,
            onPressed: _retakeDocument,
          ),
        ] else
          WmButton(
            label: 'Take photo',
            icon: Icons.photo_camera_outlined,
            onPressed: () => setState(() => _captured = true),
          ),
      ],
    );
  }

  Widget _reviewStep() {
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.all(WmSpacing.screen),
      children: [
        const WmStepIndicator(current: 3, total: 3, label: 'Review'),
        const SizedBox(height: WmSpacing.lg),
        _reviewRow(
          icon: Icons.badge_outlined,
          title: _document.label,
          subtitle: 'Photo taken',
          onRetake: _retakeDocument,
        ),
        _reviewRow(
          icon: Icons.face_outlined,
          title: 'Selfie check',
          subtitle: 'Liveness passed',
          onRetake: () => _goTo(_Step.liveness),
        ),
        const SizedBox(height: WmSpacing.lg),
        MergeSemantics(
          child: Row(
            children: [
              Checkbox(
                value: _confirmed,
                onChanged: _submitting
                    ? null
                    : (value) => setState(() => _confirmed = value ?? false),
              ),
              const Expanded(
                child: Text(
                  'I confirm these are mine, and I agree to Wiremit checking '
                  'them to verify my identity.',
                  style: WmText.body,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: WmSpacing.md),
        Text(
          'This is a demo. No photo was taken or saved.',
          style: WmText.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpacing.xl),
        WmButton(
          label: _submitting ? 'Submitting' : 'Submit',
          loading: _submitting,
          onPressed: _confirmed ? _submit : null,
        ),
      ],
    );
  }

  Widget _reviewRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onRetake,
  }) {
    return WmListRow(
      leading: Icon(icon),
      title: title,
      subtitle: subtitle,
      trailing: WmButton(
        label: 'Retake',
        variant: WmButtonVariant.text,
        onPressed: _submitting ? null : onRetake,
      ),
    );
  }

  Widget _submittedStep() {
    return ResultView(
      icon: Icons.task_alt,
      color: context.colors.success,
      title: 'Submitted',
      message:
          "We're checking your details. You can keep using your card while "
          'you wait, and Home will show when it is done.',
      children: [
        WmButton(
          label: 'Back to Home',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
