import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatters.dart';
import '../../domain/models.dart';

class ActivityRow extends StatelessWidget {
  const ActivityRow(this.activity, {super.key, required this.now});

  final Activity activity;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return WmListRow(
      title: activity.name,
      subtitle: formatWhen(activity.occurredAt, now: now),
      leading: InitialsAvatar(activity.name),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: context.hasLargeText
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          WmAmount(formatMoney(activity.amount), style: WmText.body),
          const SizedBox(height: WmSpacing.xs),
          switch (activity.status) {
            ActivityStatus.pending => const WmStatusChip.pending(),
            ActivityStatus.paid => const WmStatusChip.paid(),
            ActivityStatus.failed => const WmStatusChip.failed(),
            ActivityStatus.cancelled => const WmStatusChip.cancelled(),
          },
        ],
      ),
    );
  }
}

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(WmSpacing.xs),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.surface,
          border: Border.all(color: c.border),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initialsOf(name),
            style: WmText.caption.copyWith(color: c.textSecondary),
          ),
        ),
      ),
    );
  }
}
