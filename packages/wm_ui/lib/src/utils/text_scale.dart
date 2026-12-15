import 'package:flutter/widgets.dart';

extension WmTextScale on BuildContext {
  /// Returns true if the user has enabled large text in their device settings.
  bool get hasLargeText => MediaQuery.textScalerOf(this).scale(1) > 1.3;
}
