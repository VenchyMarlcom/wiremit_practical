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
