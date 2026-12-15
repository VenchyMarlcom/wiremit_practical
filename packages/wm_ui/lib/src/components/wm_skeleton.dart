import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_theme.dart';

// Loading placeholder
class WmSkeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;

  const WmSkeleton({
    super.key,
    this.width,
    required this.height,
    this.radius = WmRadius.input,
  });

  @override
  State<WmSkeleton> createState() => _WmSkeletonState();
}

class _WmSkeletonState extends State<WmSkeleton>
    with SingleTickerProviderStateMixin {
  // used directly as the opacity, so it pulses between 0.5 and 1
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.5,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // reduce motion
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1; // also stops it
      return;
    }
    if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _pulse,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: context.colors.border,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}