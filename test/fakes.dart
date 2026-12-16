import 'package:wiremit_practical/core/device_auth.dart';
import 'package:wiremit_practical/domain/account_repository.dart';
import 'package:wiremit_practical/domain/models.dart';

class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository({this.fail = false});

  bool fail;

  @override
  Future<Account> load() async {
    if (fail) throw const AccountLoadException();
    return Account(
      customer: const Customer(
        fullName: 'Rudo Moyo',
        maskedPhone: '+263 77 *** 4567',
      ),
      balance: const Money(currency: 'USD', minorUnits: 124050),
      card: const PaymentCard(
        name: 'Wiremit Visa',
        network: 'VISA',
        number: '4000 0000 0000 4417',
        lastFour: '4417',
        expiry: '08/29',
      ),
      activity: [
        Activity(
          id: 'act_0001',
          name: 'Tariro M.',
          amount: const Money(currency: 'USD', minorUnits: 10000),
          status: ActivityStatus.pending,
          occurredAt: DateTime.now(),
        ),
      ],
    );
  }
}

class FakeDeviceAuth implements DeviceAuth {
  const FakeDeviceAuth();

  @override
  Future<bool> confirm(String reason) async => true;
}
