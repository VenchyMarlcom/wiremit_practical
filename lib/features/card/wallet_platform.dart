import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';

// Apple Wallet on iOS, Google Wallet for everything else
WmWalletPlatform walletPlatformOf(BuildContext context) {
  final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
  return isIOS ? WmWalletPlatform.apple : WmWalletPlatform.google;
}