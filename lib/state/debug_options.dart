import 'package:flutter/foundation.dart';

import 'liveness_controller.dart';

/// Switches for showing failure states. Reached from the Profile tab.
class DebugOptions extends ChangeNotifier {
  bool failDashboard = false;
  bool cardNotEligible = false;
  LivenessResult livenessResult = LivenessResult.pass;

  void setFailDashboard(bool value) {
    failDashboard = value;
    notifyListeners();
  }

  void setCardNotEligible(bool value) {
    cardNotEligible = value;
    notifyListeners();
  }

  void setLivenessResult(LivenessResult value) {
    livenessResult = value;
    notifyListeners();
  }
}
