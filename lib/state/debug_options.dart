import 'package:flutter/foundation.dart';

/// Switches for showing failure states. Reached from the Profile tab.
class DebugOptions extends ChangeNotifier {
  bool failDashboard = false;
  bool cardNotEligible = false;

  void setFailDashboard(bool value) {
    failDashboard = value;
    notifyListeners();
  }

  void setCardNotEligible(bool value) {
    cardNotEligible = value;
    notifyListeners();
  }
}
