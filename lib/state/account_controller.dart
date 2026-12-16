import 'package:flutter/foundation.dart';

import '../domain/account_repository.dart';
import '../domain/models.dart';

enum LoadStatus { loading, ready, error }

/// Holds the account, plus the statuses that flows A and B update.
class AccountController extends ChangeNotifier {
  AccountController(this._repository);

  final AccountRepository _repository;
  bool _disposed = false;

  LoadStatus _status = LoadStatus.loading;
  LoadStatus get status => _status;

  Account? _account;
  Account? get account => _account;

  /// True when a refresh failed but older data is still on screen.
  bool _refreshFailed = false;
  bool get refreshFailed => _refreshFailed;

  IdentityStatus _identity = IdentityStatus.notStarted;
  IdentityStatus get identity => _identity;

  bool _cardInWallet = false;
  bool get cardInWallet => _cardInWallet;

  /// Starts from scratch: skeletons first, then data or the error state.
  Future<void> load() {
    _account = null;
    _refreshFailed = false;
    _status = LoadStatus.loading;
    notifyListeners();
    return _fetch();
  }

  /// Keeps the current data visible while new data loads.
  Future<void> refresh() => _account == null ? load() : _fetch();

  Future<void> _fetch() async {
    try {
      _account = await _repository.load();
      _status = LoadStatus.ready;
      _refreshFailed = false;
    } on Exception {
      if (_account == null) {
        _status = LoadStatus.error;
      } else {
        _refreshFailed = true;
      }
    }
    if (!_disposed) notifyListeners();
  }

  void markCardAdded() {
    _cardInWallet = true;
    notifyListeners();
  }

  void setIdentity(IdentityStatus value) {
    _identity = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
