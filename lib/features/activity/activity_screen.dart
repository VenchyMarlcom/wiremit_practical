import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../state/account_controller.dart';
import '../home/load_error.dart';
import 'activity_row.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AccountController>();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(WmSpacing.screen),
            child: Semantics(
              header: true,
              child: const Text('Activity', style: WmText.title),
            ),
          ),
          Expanded(
            child: switch (controller.status) {
              LoadStatus.loading => const _Loading(),
              LoadStatus.error => LoadError(onRetry: controller.load),
              LoadStatus.ready => _ActivityList(controller),
            },
          ),
        ],
      ),
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList(this.controller);

  final AccountController controller;

  @override
  Widget build(BuildContext context) {
    final items = controller.account!.activity;
    final now = DateTime.now();
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(WmSpacing.screen),
              children: const [
                Text('No activity yet', style: WmText.heading),
                SizedBox(height: WmSpacing.xs),
                Text(
                  'Money you send and receive will show here.',
                  style: WmText.body,
                ),
              ],
            )
          // Builds only the rows on screen, not all 1,000.
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: WmSpacing.screen,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) =>
                  ActivityRow(items[index], now: now),
            ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading activity',
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: WmSpacing.screen),
        children: [
          for (var i = 0; i < 8; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: WmSpacing.lg),
              child: WmSkeleton(height: 48),
            ),
        ],
      ),
    );
  }
}
