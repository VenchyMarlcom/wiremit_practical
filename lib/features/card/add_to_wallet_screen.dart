import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';
import '../../domain/models.dart';
import '../../state/account_controller.dart';
import '../../state/add_card_controller.dart';
import '../../state/debug_options.dart';
import '../common/result_view.dart';
import '../common/screen_header.dart';
import 'wallet_platform.dart';

class AddToWalletScreen extends StatefulWidget {
  const AddToWalletScreen({super.key});

  @override
  State<AddToWalletScreen> createState() => _AddToWalletScreenState();
}

class _AddToWalletScreenState extends State<AddToWalletScreen> {
  final _codeController = TextEditingController();
  late final Account _account;
  late final AddCardController _addCard;
  bool _agreed = false;

  @override
  void initState() {
    super.initState();
    final accounts = context.read<AccountController>();
    final debug = context.read<DebugOptions>();

    _account = accounts.account!;
    _addCard = AddCardController(
      isEligible: !debug.cardNotEligible,
      onAdded: accounts.markCardAdded,
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    _addCard.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await _addCard.submit(_codeController.text);
    if (!mounted) return;
    _codeController.clear();
  }

  void _showTerms() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const _TermsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = walletPlatformOf(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(WmSpacing.sm),
              child: ScreenHeader(wallet.label),
            ),
            Expanded(
              child: ListenableBuilder(
                // _codeController is here so the button enables as they type
                listenable: Listenable.merge([_addCard, _codeController]),
                builder: (context, _) => _buildStep(wallet.walletName),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(String walletName) {
    final colors = context.colors;

    switch (_addCard.step) {
      case AddCardStep.confirm:
      case AddCardStep.adding:
        return _buildForm(walletName);

      case AddCardStep.added:
        return _buildResult(
          icon: Icons.check_circle_outline,
          color: colors.success,
          title: 'Card added',
          message:
              'Your card ending ${_account.card.lastFour} is in $walletName. '
              'Unlock your phone and hold it near the reader to pay.',
        );

      case AddCardStep.tooManyTries:
        return _buildResult(
          icon: Icons.lock_outline,
          color: colors.error,
          title: 'Too many wrong codes',
          message:
              'Your card was not added. Go back and start again to get a '
              'new code.',
        );

      case AddCardStep.notEligible:
        return _buildResult(
          icon: Icons.credit_card_off_outlined,
          color: colors.error,
          title: "This card can't be added",
          message:
              "$walletName doesn't support this card yet. You can still use "
              'it in shops and online.',
        );
    }
  }

  Widget _buildResult({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
  }) {
    return ResultView(
      icon: icon,
      color: color,
      title: title,
      message: message,
      children: [
        WmButton(
          label: 'Done',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildForm(String walletName) {
    final card = _account.card;
    final adding = _addCard.step == AddCardStep.adding;
    final resendIn = _addCard.resendIn;
    final canSubmit = _agreed && _codeController.text.length == 6;

    return ListView(
      padding: const EdgeInsets.all(WmSpacing.screen),
      children: [
        WmCardTile(
          name: card.name,
          lastFour: card.lastFour,
          detail: 'Expires ${card.expiry}',
        ),
        const SizedBox(height: WmSpacing.xl),
        const Text("Confirm it's you", style: WmText.title),
        const SizedBox(height: WmSpacing.xs),
        Text(
          'We sent a 6-digit code to ${_account.customer.maskedPhone}.',
          style: WmText.body.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: WmSpacing.lg),
        WmCodeInput(
          controller: _codeController,
          label: '6-digit code',
          enabled: !adding,
          errorText: _addCard.error,
        ),
        WmButton(
          label: resendIn > 0 ? 'Resend code in ${resendIn}s' : 'Resend code',
          variant: WmButtonVariant.text,
          onPressed: resendIn > 0 || adding ? null : _addCard.resendCode,
        ),
        CheckboxListTile(
          value: _agreed,
          onChanged: adding
              ? null
              : (value) => setState(() => _agreed = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'I agree to the card terms for digital wallets',
            style: WmText.body,
          ),
        ),
        WmButton(
          label: 'Read the terms',
          variant: WmButtonVariant.text,
          onPressed: _showTerms,
        ),
        const SizedBox(height: WmSpacing.lg),
        WmButton(
          label: adding ? 'Adding to $walletName' : 'Verify and add card',
          loading: adding,
          onPressed: canSubmit ? _submit : null,
        ),
      ],
    );
  }
}

class _TermsSheet extends StatelessWidget {
  const _TermsSheet();

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(WmSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Card terms for digital wallets', style: WmText.title),
            SizedBox(height: WmSpacing.md),
            // TODO: replace with the real terms
            Text(
              'Sample terms. Anyone who can unlock your phone may be able to '
              'pay with this card. Tell us straight away if you lose your '
              'phone. You can remove the card from your wallet at any time.',
              style: WmText.body,
            ),
          ],
        ),
      ),
    );
  }
}