import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../domain/models.dart';
import '../../state/account_controller.dart';
import '../../state/app_settings.dart';
import '../../state/debug_options.dart';
import '../../state/liveness_controller.dart';
import '../gallery/gallery_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final debug = context.watch<DebugOptions>();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(WmSpacing.screen),
        children: [
          Semantics(
            header: true,
            child: const Text('Profile', style: WmText.title),
          ),
          const SizedBox(height: WmSpacing.xl),
          const Text('Theme', style: WmText.heading),
          const SizedBox(height: WmSpacing.md),
          WmSegmentedControl<ThemeMode>(
            segments: const {
              ThemeMode.system: 'System',
              ThemeMode.light: 'Light',
              ThemeMode.dark: 'Dark',
            },
            selected: settings.themeMode,
            onChanged: settings.setThemeMode,
          ),
          const SizedBox(height: WmSpacing.xl),
          const Text('Reviewer tools', style: WmText.heading),
          MergeSemantics(
            child: WmListRow(
              title: 'Make the dashboard fail',
              subtitle: 'Reloads Home and Activity with an error',
              trailing: Switch(
                value: debug.failDashboard,
                onChanged: (value) {
                  debug.setFailDashboard(value);
                  context.read<AccountController>().load();
                },
              ),
            ),
          ),
          MergeSemantics(
            child: WmListRow(
              title: 'Make the card not eligible',
              subtitle: 'Adding it to a wallet will fail',
              trailing: Switch(
                value: debug.cardNotEligible,
                onChanged: debug.setCardNotEligible,
              ),
            ),
          ),
          const SizedBox(height: WmSpacing.sm),
          const Text('Liveness check result', style: WmText.body),
          const SizedBox(height: WmSpacing.sm),
          WmSegmentedControl<LivenessResult>(
            segments: const {
              LivenessResult.pass: 'Pass',
              LivenessResult.fail: 'Fail',
              LivenessResult.timeout: 'Time out',
            },
            selected: debug.livenessResult,
            onChanged: debug.setLivenessResult,
          ),
          const SizedBox(height: WmSpacing.sm),
          WmListRow(
            title: 'Approve my identity',
            subtitle: 'Shows the verified status on Home',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.read<AccountController>().setIdentity(
              IdentityStatus.verified,
            ),
          ),
          WmListRow(
            title: 'Component gallery',
            subtitle: 'Every component in each state',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const GalleryScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
