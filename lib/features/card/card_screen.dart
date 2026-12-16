import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../core/device_auth.dart';
import '../../domain/models.dart';
import '../../state/account_controller.dart';
import '../home/load_error.dart';
import 'add_to_wallet_screen.dart';
import 'wallet_platform.dart';

class CardScreen extends StatefulWidget {
  const CardScreen({super.key});

  @override
  State<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends State<CardScreen> {
  late final AppLifecycleListener _lifecycleListener;
  Timer? _hideTimer;

  bool _detailsVisible = false;
  bool _frozen = false;
  bool _contactless = true;
  bool _onlinePayments = true;

  @override
  void initState() {
    super.initState();
    // so the card number doesn't show up in the app switcher
    _lifecycleListener = AppLifecycleListener(onInactive: _hideDetails);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _hideDetails() {
    _hideTimer?.cancel();
    if (!mounted || !_detailsVisible) return;
    setState(() => _detailsVisible = false);
  }

  Future<void> _revealDetails() async {
    final deviceAuth = context.read<DeviceAuth>();
    final confirmed = await deviceAuth.confirm(
      'Confirm it is you to see your card details',
    );
    if (!mounted) return;

    if (!confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "We couldn't confirm it's you. Check that your phone has a screen "
            'lock, then try again.',
          ),
        ),
      );
      return;
    }

    setState(() => _detailsVisible = true);
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 30), _hideDetails);
  }

  void _showLimits() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const _LimitsSheet(),
    );
  }

  void _openAddToWallet() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AddToWalletScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<AccountController>();

    return SafeArea(child: _buildBody(accounts));
  }

  Widget _buildBody(AccountController accounts) {
    switch (accounts.status) {
      case LoadStatus.loading:
        return const Padding(
          padding: EdgeInsets.all(WmSpacing.screen),
          child: WmSkeleton(height: 200, radius: WmRadius.card),
        );
      case LoadStatus.error:
        return LoadError(onRetry: accounts.load);
      case LoadStatus.ready:
        return _buildCard(accounts.account!, accounts.cardInWallet);
    }
  }

  Widget _buildCard(Account account, bool inWallet) {
    final card = account.card;

    return ListView(
      padding: const EdgeInsets.all(WmSpacing.screen),
      children: [
        Semantics(
          header: true,
          child: const Text('Your card', style: WmText.title),
        ),
        const SizedBox(height: WmSpacing.lg),
        WmCardFace(
          brand: 'wiremit',
          network: card.network,
          number: _detailsVisible
              ? card.number
              : '•••• •••• •••• ${card.lastFour}',
          numberSemantics: _detailsVisible
              ? 'Card number ${card.number}'
              : 'Card ending ${card.lastFour}',
          holder: account.customer.fullName.toUpperCase(),
          expiry: card.expiry,
        ),
        const SizedBox(height: WmSpacing.lg),
        _buildActions(),
        const SizedBox(height: WmSpacing.lg),
        _buildWalletSection(inWallet),
        const SizedBox(height: WmSpacing.lg),
        WmListRow(
          title: 'Status',
          trailing: _frozen
              ? const WmStatusChip('Frozen')
              : const WmStatusChip.active(),
        ),
        _SwitchRow(
          title: 'Contactless payments',
          value: _contactless,
          onChanged: (value) => setState(() => _contactless = value),
        ),
        _SwitchRow(
          title: 'Online payments',
          value: _onlinePayments,
          onChanged: (value) => setState(() => _onlinePayments = value),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _CardAction(
            icon: Icons.ac_unit,
            label: _frozen ? 'Unfreeze' : 'Freeze',
            onTap: () => setState(() => _frozen = !_frozen),
          ),
        ),
        Expanded(
          child: _detailsVisible
              ? _CardAction(
                  icon: Icons.visibility_off_outlined,
                  label: 'Hide details',
                  onTap: _hideDetails,
                )
              : _CardAction(
                  icon: Icons.visibility_outlined,
                  label: 'Show details',
                  onTap: _revealDetails,
                ),
        ),
        Expanded(
          child: _CardAction(
            icon: Icons.speed_outlined,
            label: 'Limits',
            onTap: _showLimits,
          ),
        ),
      ],
    );
  }

  Widget _buildWalletSection(bool inWallet) {
    final wallet = walletPlatformOf(context);

    if (inWallet) {
      return WmListRow(
        title: 'Ready to pay with your phone',
        trailing: WmStatusChip(
          'In ${wallet.walletName}',
          tone: WmTone.success,
        ),
      );
    }

    return Column(
      children: [
        WmWalletButton(
          platform: wallet,
          onPressed: _frozen ? null : _openAddToWallet,
        ),
        if (_frozen) ...[
          const SizedBox(height: WmSpacing.sm),
          const Text('Unfreeze your card to add it.', style: WmText.caption),
        ],
      ],
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // merged so screen readers treat the icon and label as one button
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(WmRadius.card),
          child: Padding(
            padding: const EdgeInsets.all(WmSpacing.sm),
            child: Column(
              children: [
                Icon(icon, size: WmSize.icon),
                const SizedBox(height: WmSpacing.xs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: WmText.caption,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: WmListRow(
        title: title,
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}

class _LimitsSheet extends StatelessWidget {
  const _LimitsSheet();

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(WmSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Spending limits', style: WmText.title),
            SizedBox(height: WmSpacing.sm),
            // TODO: hardcoded for now, should come from the accountt
            WmListRow(title: 'Per day', trailing: Text('USD 500.00')),
            WmListRow(title: 'Per month', trailing: Text('USD 2,000.00')),
            Text(
              'Verify your identity to raise these limits.',
              style: WmText.caption,
            ),
          ],
        ),
      ),
    );
  }
}