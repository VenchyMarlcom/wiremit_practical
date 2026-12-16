import 'package:material_ui/material_ui.dart';

import '../core/settings_store.dart';

/// Choices the app remembers between launches.
class AppSettings extends ChangeNotifier {
  AppSettings(this._store);

  static const _themeKey = 'theme_mode';
  static const _hideBalanceKey = 'hide_balance';

  final SettingsStore _store;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool _hideBalance = false;
  bool get hideBalance => _hideBalance;

  /// Call before the first frame, so the app never flashes the wrong theme or
  /// a balance the customer chose to hide.
  Future<void> restore() async {
    try {
      final theme = await _store.read(_themeKey);
      _themeMode = ThemeMode.values.asNameMap()[theme] ?? ThemeMode.system;
      _hideBalance = await _store.read(_hideBalanceKey) == 'true';
    } on Exception {
      // Unreadable settings should never stop the app from opening.
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    return _save(_themeKey, mode.name);
  }

  Future<void> toggleHideBalance() {
    _hideBalance = !_hideBalance;
    notifyListeners();
    return _save(_hideBalanceKey, '$_hideBalance');
  }

  Future<void> _save(String key, String value) async {
    try {
      await _store.write(key, value);
    } on Exception {
      // The choice still applies until the app closes.
    }
  }
}
