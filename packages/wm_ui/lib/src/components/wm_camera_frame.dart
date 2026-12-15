import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_theme.dart';

enum WmFrameShape { document, oval }

class WmCameraFrame extends StatelessWidget {
  final WmFrameShape shape;
  final String semanticLabel;
  final Widget? preview; // null on simulators, we show an icon instead
  final double progress; // 0-1, oval only

  const WmCameraFrame({
    super.key,
    required this.shape,
    required this.semanticLabel,
    this.preview,
    this.progress = 0,
  });

  @override
  Widget build(BuildContext context) {
    final oval = shape == WmFrameShape.oval;

    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: oval ? 3 / 4 : 4 / 3,
        child: oval ? _buildOval(context) : _buildDocument(context),
      ),
    );
  }

  Widget _buildOval(BuildContext context) {
    final colors = context.colors;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: progress.clamp(0.0, 1.0)),
      duration: WmMotion.of(context),
      curve: WmMotion.curve,
      builder: (_, value, child) => CustomPaint(
        foregroundPainter: _RingPainter(value, colors.border, colors.primary),
        child: child,
      ),
      child: Padding(
        padding: const EdgeInsets.all(WmSpacing.md),
        child: ClipOval(
          child: preview ?? _placeholder(context, Icons.face_outlined),
        ),
      ),
    );
  }

  Widget _buildDocument(BuildContext context) {
    final colors = context.colors;

    return CustomPaint(
      foregroundPainter: _CornersPainter(colors.textPrimary, colors.surface),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(WmRadius.card),
        child: preview ?? _placeholder(context, Icons.badge_outlined),
      ),
    );
  }

  Widget _placeholder(BuildContext context, IconData icon) {
    return ColoredBox(
      color: context.colors.border,
      child: Center(
        child: Icon(
          icon,
          size: WmSpacing.xxl * 2,
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..strokeWidth = width
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round;

class _RingPainter extends CustomPainter {
  final double progress;
  final Color track;
  final Color active;

  _RingPainter(this.progress, this.track, this.active);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(WmSpacing.xs);
    canvas.drawOval(rect, _stroke(track, 4));
    canvas.drawArc(rect, -pi / 2, 2 * pi * progress, false, _stroke(active, 4));
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.track != track || old.active != active;
}

class _CornersPainter extends CustomPainter {
  final Color line;
  final Color halo;

  _CornersPainter(this.line, this.halo);

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(WmSpacing.lg);
    const arm = WmSpacing.xl;
    final path = Path();

    void corner(Offset p, double dx, double dy) {
      path
        ..moveTo(p.dx + dx, p.dy)
        ..lineTo(p.dx, p.dy)
        ..lineTo(p.dx, p.dy + dy);
    }

    corner(r.topLeft, arm, arm);
    corner(r.topRight, -arm, arm);
    corner(r.bottomRight, -arm, -arm);
    corner(r.bottomLeft, arm, -arm);

    // halo first, otherwise the corners disappear on dark/busy photos
    canvas.drawPath(path, _stroke(halo, 6));
    canvas.drawPath(path, _stroke(line, 3));
  }

  @override
  bool shouldRepaint(_CornersPainter old) =>
      old.line != line || old.halo != halo;
}