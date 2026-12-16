import 'models.dart';


abstract interface class AccountRepository {
  Future<Account> load();
}

class AccountLoadException implements Exception {
  const AccountLoadException();
}
