import 'dart:async';
import 'package:flutter/foundation.dart';

enum AddCardStep { confirm, adding, added, tooManyTries, notEligible }


class AddCardController extends ChangeNotifier {
  AddCardController({
    required this.isEligible,
    required this.onAdded,
    this.delay = const Duration(milliseconds: 1500),
  }) {
    _startResendTimer();
  }

  static const _wrongCode = '000000';
  static const _resendSeconds = 45;

  final bool isEligible;
  final VoidCallback onAdded;
  final Duration delay;

  Timer? _resendTimer;
  bool _disposed = false;

  AddCardStep step = AddCardStep.confirm;
  int triesLeft = 3;
  int resendIn = _resendSeconds;
  String? error;

  Future<void> submit(String code) async {
    step = AddCardStep.adding;
    error = null;
    notifyListeners();

    await Future<void>.delayed(delay);
    if (_disposed) return;

    if (!isEligible) {
      step = AddCardStep.notEligible;
    } else if (code != _wrongCode) {
      step = AddCardStep.added;
      onAdded();
    } else if (--triesLeft == 0) {
      step = AddCardStep.tooManyTries;
    } else {
      step = AddCardStep.confirm;
      final tries = triesLeft == 1 ? '1 try' : '$triesLeft tries';
      error = "That code isn't right. You have $tries left.";
    }
    notifyListeners();
  }

  void resendCode() {
    error = null;
    _startResendTimer();
    notifyListeners();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    resendIn = _resendSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      resendIn--;
      if (resendIn == 0) timer.cancel();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _resendTimer?.cancel();
    super.dispose();
  }
}
