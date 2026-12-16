import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatters.dart';
import '../../domain/models.dart';
import '../../state/account_controller.dart';
import '../../state/app_settings.dart';
import '../activity/activity_row.dart';
import '../card/wallet_platform.dart';
import '../home/load_error.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onSeeAllActivity,
    this.onManageCard,
    this.onVerifyIdentity,
  });

  final VoidCallback onSeeAllActivity;

  /// The card and identity links stay hidden until these are provided.
  final VoidCallback? onManageCard;
  final VoidCallback? onVerifyIdentity;

  static const _recentCount = 3;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AccountController>();
    return SafeArea(
      child: switch (controller.status) {
        LoadStatus.loading => const _DashboardSkeleton(),
        LoadStatus.error => LoadError(onRetry: controller.load),
        LoadStatus.ready => _content(context, controller),
      },
    );
  }

  Widget _content(BuildContext context, AccountController controller) {
    final account = controller.account!;
    final now = DateTime.now();
    final recent = account.activity.take(_recentCount);
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(WmSpacing.screen),
        children: [
          _Greeting(customer: account.customer, now: now),
          const SizedBox(height: WmSpacing.lg),
          _BalanceCard(
            balance: account.balance,
            refreshFailed: controller.refreshFailed,
          ),
          const SizedBox(height: WmSpacing.md),
          _IdentityBanner(
            status: controller.identity,
            onStart: onVerifyIdentity,
          ),
          const SizedBox(height: WmSpacing.lg),
          _SectionHeader('Your card', action: 'Manage', onTap: onManageCard),
          WmCardTile(
            name: account.card.name,
            lastFour: account.card.lastFour,
            status: controller.cardInWallet
                ? WmStatusChip(
                    'In ${walletPlatformOf(context).walletName}',
                    tone: WmTone.success,
                  )
                : const WmStatusChip('Not in wallet'),
            onTap: onManageCard,
          ),
          const SizedBox(height: WmSpacing.lg),
          _SectionHeader(
            'Recent activity',
            action: 'See all',
            onTap: onSeeAllActivity,
          ),
          if (recent.isEmpty)
            const Text('No activity yet', style: WmText.body)
          else
            for (final item in recent) ActivityRow(item, now: now),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.customer, required this.now});

  final Customer customer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        InitialsAvatar(customer.fullName),
        const SizedBox(width: WmSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingFor(now),
                style: WmText.caption.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              Text(customer.firstName, style: WmText.heading),
            ],
          ),
        ),
        IconButton(
          tooltip: dark ? 'Use light theme' : 'Use dark theme',
          icon: Icon(
            dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: () => context.read<AppSettings>().setThemeMode(
            dark ? ThemeMode.light : ThemeMode.dark,
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.refreshFailed});

  final Money balance;
  final bool refreshFailed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hidden = context.select<AppSettings, bool>((s) => s.hideBalance);
    return Container(
      padding: const EdgeInsets.all(WmSpacing.lg),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Available balance',
                  style: WmText.caption.copyWith(color: c.textSecondary),
                ),
              ),
              IconButton(
                tooltip: hidden ? 'Show balance' : 'Hide balance',
                icon: Icon(
                  hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    context.read<AppSettings>().toggleHideBalance(),
              ),
            ],
          ),
          WmAmount(formatMoney(balance), hidden: hidden),
          const SizedBox(height: WmSpacing.xs),
          if (refreshFailed)
            Semantics(
              liveRegion: true,
              child: Text(
                "Couldn't refresh. This is your last known balance.",
                style: WmText.caption.copyWith(color: c.error),
              ),
            )
          else
            Text(
              'Updated just now',
              style: WmText.caption.copyWith(color: c.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner({required this.status, required this.onStart});

  final IdentityStatus status;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final notStarted = status == IdentityStatus.notStarted;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WmSpacing.md,
        vertical: WmSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(WmRadius.card),
        border: Border.all(color: c.border),
      ),
      child: WmListRow(
        leading: Icon(
          notStarted ? Icons.badge_outlined : Icons.verified_user_outlined,
          color: c.textSecondary,
        ),
        title: switch (status) {
          IdentityStatus.notStarted => 'Verify your identity',
          IdentityStatus.inReview => "We're checking your identity",
          IdentityStatus.verified => 'Your identity is verified',
        },
        subtitle: notStarted ? 'Raise your limits in a few minutes' : null,
        trailing: switch (status) {
          IdentityStatus.notStarted when onStart != null => Text(
            'Start',
            style: WmText.button.copyWith(color: c.primary),
          ),
          IdentityStatus.notStarted => const WmStatusChip('Not started'),
          IdentityStatus.inReview => const WmStatusChip(
            'In review',
            tone: WmTone.warning,
          ),
          IdentityStatus.verified => const WmStatusChip(
            'Verified',
            tone: WmTone.success,
          ),
        },
        onTap: notStarted ? onStart : null,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {required this.action, this.onTap});

  final String title;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: WmSize.touchTarget),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: WmText.heading),
            ),
          ),
          if (onTap != null)
            Flexible(
              child: WmButton(
                label: action,
                variant: WmButtonVariant.text,
                onPressed: onTap,
              ),
            ),
        ],
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading your account',
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(WmSpacing.screen),
        children: const [
          WmSkeleton(height: 40),
          SizedBox(height: WmSpacing.lg),
          WmSkeleton(height: 140, radius: WmRadius.card),
          SizedBox(height: WmSpacing.md),
          WmSkeleton(height: 72, radius: WmRadius.card),
          SizedBox(height: WmSpacing.xl),
          WmSkeleton(height: 72, radius: WmRadius.card),
          SizedBox(height: WmSpacing.xl),
          WmSkeleton(height: 48),
          SizedBox(height: WmSpacing.md),
          WmSkeleton(height: 48),
        ],
      ),
    );
  }
}
