import 'package:material_ui/material_ui.dart';

import '../activity/activity_screen.dart';
import '../card/card_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../identity/identity_screen.dart';
import '../profile/profile_screen.dart';

/// The bottom tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _cardsTab = 1;
  static const _activityTab = 2;

  int _tab = 0;

  void _open(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keeps each tab's scroll position when switching.
      body: IndexedStack(
        index: _tab,
        children: [
          DashboardScreen(
            onManageCard: () => _open(_cardsTab),
            onVerifyIdentity: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const IdentityScreen()),
            ),
            onSeeAllActivity: () => _open(_activityTab),
          ),
          const CardScreen(),
          const ActivityScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _open,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.credit_card_outlined),
            label: 'Cards',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
