import 'package:material_ui/material_ui.dart';

import '../tokens/wm_dimensions.dart';
import '../tokens/wm_text.dart';

enum WmWalletPlatform {
  apple('Apple Wallet'),
  google('Google Wallet');

  final String walletName;

  const WmWalletPlatform(this.walletName);

  String get label => 'Add to $walletName';
}

// Colours are hardcoded on purpose, Apple and Google decide how this looks
// so it stays black in dark mode too.
class WmWalletButton extends StatelessWidget {
  final WmWalletPlatform platform;
  final VoidCallback? onPressed;
  final Widget? logo; // official logo, falls back to a generic icon

  const WmWalletButton({
    super.key,
    required this.platform,
    required this.onPressed,
    this.logo,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Material(
            color: Colors.black,
            shape: const StadiumBorder(
              side: BorderSide(color: Color(0xFF747775)),
            ),
            child: InkWell(
              onTap: onPressed,
              customBorder: const StadiumBorder(),
              child: _buildContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    const fallbackIcon = Icon(
      Icons.account_balance_wallet_outlined,
      size: WmSize.icon,
      color: Colors.white,
    );

    return Container(
      constraints: const BoxConstraints(minHeight: WmSize.button),
      padding: const EdgeInsets.symmetric(
        horizontal: WmSpacing.xl,
        vertical: WmSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(child: logo ?? fallbackIcon),
          const SizedBox(width: WmSpacing.sm),
          Flexible(
            child: Text(
              platform.label,
              textAlign: TextAlign.center,
              style: WmText.button.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}