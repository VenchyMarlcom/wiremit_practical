import '../domain/models.dart';


class AccountDto {
  const AccountDto._({
    required this.customer,
    required this.currency,
    required this.balanceMinor,
    required this.card,
    required this.activity,
  });

  factory AccountDto.fromJson(Map<String, dynamic> json) {
    final balance = json['balance'] as Map<String, dynamic>;
    return AccountDto._(
      customer: json['customer'] as Map<String, dynamic>,
      currency: balance['currency'] as String,
      balanceMinor: balance['amountMinor'] as int,
      card: json['card'] as Map<String, dynamic>,
      activity: [
        for (final item in json['activity'] as List<dynamic>)
          ActivityDto.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final Map<String, dynamic> customer;
  final String currency;
  final int balanceMinor;
  final Map<String, dynamic> card;
  final List<ActivityDto> activity;

  Account toDomain({required DateTime now}) {
    return Account(
      customer: Customer(
        fullName: customer['fullName'] as String,
        maskedPhone: customer['maskedPhone'] as String,
      ),
      balance: Money(currency: currency, minorUnits: balanceMinor),
      card: PaymentCard(
        name: card['name'] as String,
        network: card['network'] as String,
        number: card['number'] as String,
        lastFour: card['lastFour'] as String,
        expiry: card['expiry'] as String,
      ),
      activity: [
        for (final item in activity)
          item.toDomain(currency: currency, now: now),
      ],
    );
  }
}

class ActivityDto {
  const ActivityDto._({
    required this.id,
    required this.name,
    required this.amountMinor,
    required this.status,
    required this.minutesAgo,
  });

  factory ActivityDto.fromJson(Map<String, dynamic> json) {
    return ActivityDto._(
      id: json['id'] as String,
      name: json['name'] as String,
      amountMinor: json['amountMinor'] as int,
      status: json['status'] as String,
      minutesAgo: json['minutesAgo'] as int,
    );
  }

  final String id;
  final String name;
  final int amountMinor;
  final String status;

  final int minutesAgo;

  Activity toDomain({required String currency, required DateTime now}) {
    return Activity(
      id: id,
      name: name,
      amount: Money(currency: currency, minorUnits: amountMinor),
      status: ActivityStatus.values.byName(status),
      occurredAt: now.subtract(Duration(minutes: minutesAgo)),
    );
  }
}
