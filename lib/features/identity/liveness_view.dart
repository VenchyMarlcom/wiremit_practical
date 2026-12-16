import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../state/debug_options.dart';
import '../../state/liveness_controller.dart';
import '../common/result_view.dart';

class LivenessView extends StatefulWidget {
  const LivenessView({super.key, required this.onPassed});

  final VoidCallback onPassed;

  @override
  State<LivenessView> createState() => _LivenessViewState();
}

class _LivenessViewState extends State<LivenessView> {
  late final LivenessController _liveness;
  int _lastPassed = 0;

  @override
  void initState() {
    super.initState();
    _liveness = LivenessController(
      result: context.read<DebugOptions>().livenessResult,
    )..addListener(_onChange);
  }

  @override
  void dispose() {
    _liveness.dispose();
    super.dispose();
  }

  void _onChange() {
    if (_liveness.passedCount > _lastPassed) HapticFeedback.lightImpact();
    _lastPassed = _liveness.passedCount;
    setState(() {});
    if (_liveness.status == LivenessStatus.passed) widget.onPassed();
  }

  @override
  Widget build(BuildContext context) {
    return switch (_liveness.status) {
      LivenessStatus.failed => _problem(
        "We couldn't match that movement. Face the light, take off glasses or "
        'a hat, and move slowly.',
      ),
      LivenessStatus.timedOut => _problem(
        'We ran out of time. Hold your phone at eye level and follow one '
        'prompt at a time. There is no rush.',
      ),
      _ => _check(),
    };
  }

  Widget _problem(String advice) {
    return ResultView(
      icon: Icons.error_outline,
      color: context.colors.error,
      title: 'Liveness failed',
      message: advice,
      children: [WmButton(label: 'Try again', onPressed: _liveness.start)],
    );
  }

  Widget _check() {
    final c = context.colors;
    final ready = _liveness.status == LivenessStatus.ready;
    return ListView(
      padding: const EdgeInsets.all(WmSpacing.screen),
      children: [
        const WmStepIndicator(current: 2, total: 3, label: 'Liveness'),
        const SizedBox(height: WmSpacing.xl),
        Center(
          child: SizedBox(
            width: 220,
            child: WmCameraFrame(
              shape: WmFrameShape.oval,
              semanticLabel:
                  'Face guide. ${_liveness.passedCount} of '
                  '${_liveness.checks.length} checks done',
              progress: _liveness.progress,
            ),
          ),
        ),
        const SizedBox(height: WmSpacing.xl),
        // A live region, so screen readers announce each new prompt.
        Semantics(
          liveRegion: true,
          child: Text(
            ready ? 'Get ready for a quick check' : _liveness.current.prompt,
            textAlign: TextAlign.center,
            style: WmText.title,
          ),
        ),
        const SizedBox(height: WmSpacing.xs),
        Text(
          ready
              ? "You'll follow 5 short prompts, so we know it's really you."
              : 'Good light, no glasses or hat',
          textAlign: TextAlign.center,
          style: WmText.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpacing.lg),
        if (ready)
          WmButton(label: 'Start check', onPressed: _liveness.start)
        else
          Wrap(
            alignment: WrapAlignment.center,
            spacing: WmSpacing.sm,
            runSpacing: WmSpacing.sm,
            children: [
              for (final (index, check) in _liveness.checks.indexed)
                index < _liveness.passedCount
                    ? WmStatusChip('✓ ${check.label}', tone: WmTone.success)
                    : WmStatusChip(check.label),
            ],
          ),
      ],
    );
  }
}
