import 'package:flutter/foundation.dart';

/// Switches for showing failure states. Reached from the Profile tab.
class DebugOptions extends ChangeNotifier {
  bool _failDashboard = false;
  bool get failDashboard => _failDashboard;
  set failDashboard(bool value) {
    _failDashboard = value;
    notifyListeners();
  }
}
