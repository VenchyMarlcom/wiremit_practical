import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

enum LivenessCheck {
  lookStraight('Look straight', 'Look straight ahead'),
  blink('Blink', 'Blink slowly'),
  turnLeft('Turn left', 'Turn your head slowly to the left'),
  turnRight('Turn right', 'Turn your head slowly to the right'),
  smile('Smile', 'Give us a smile');

  const LivenessCheck(this.label, this.prompt);

  final String label;
  final String prompt;
}

enum LivenessStatus { ready, running, passed, failed, timedOut }

/// What the mock should pretend happened. Set from the Profile tab.
enum LivenessResult { pass, fail, timeout }

/// Runs the checks one at a time. There is no face detection: a check passes
/// once [holdFor] is up, unless [result] says otherwise.
class LivenessController extends ChangeNotifier {
  LivenessController({required this.result});

  static const holdFor = Duration(seconds: 2);
  static const timeLimit = Duration(seconds: 8);

  final LivenessResult result;

  final checks = [...LivenessCheck.values];
  LivenessStatus status = LivenessStatus.ready;
  int passedCount = 0;

  Timer? _hold;
  Timer? _limit;

  LivenessCheck get current => checks[min(passedCount, checks.length - 1)];
  double get progress => passedCount / checks.length;

  /// Also used to try again, with the checks in a new order.
  void start() {
    checks.shuffle();
    passedCount = 0;
    status = LivenessStatus.running;
    _startCheck();
    notifyListeners();
  }

  void _startCheck() {
    _cancelTimers();
    _limit = Timer(timeLimit, () => _finish(LivenessStatus.timedOut));

    // A simulated problem happens on the second check.
    final hasProblem = result != LivenessResult.pass && passedCount == 1;
    if (!hasProblem) {
      _hold = Timer(holdFor, _passCheck);
    } else if (result == LivenessResult.fail) {
      _hold = Timer(holdFor, () => _finish(LivenessStatus.failed));
    }
  }

  void _passCheck() {
    passedCount++;
    if (passedCount == checks.length) return _finish(LivenessStatus.passed);
    _startCheck();
    notifyListeners();
  }

  void _finish(LivenessStatus value) {
    _cancelTimers();
    status = value;
    notifyListeners();
  }

  void _cancelTimers() {
    _hold?.cancel();
    _limit?.cancel();
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}
