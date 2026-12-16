enum ActivityStatus { pending, paid, failed, cancelled }

enum IdentityStatus { notStarted, inReview, verified }

/// Money in minor units (cents), because doubles cannot hold cents exactly.
class Money {
  const Money({required this.currency, required this.minorUnits});

  final String currency;
  final int minorUnits;
}

class Customer {
  const Customer({required this.fullName, required this.maskedPhone});

  final String fullName;
  final String maskedPhone;

  String get firstName => fullName.split(' ').first;
}

class PaymentCard {
  const PaymentCard({
    required this.name,
    required this.network,
    required this.number,
    required this.lastFour,
    required this.expiry,
  });

  final String name;
  final String network;

  /// A made-up number. Only shown after the device confirms the customer.
  final String number;
  final String lastFour;
  final String expiry;
}

class Activity {
  const Activity({
    required this.id,
    required this.name,
    required this.amount,
    required this.status,
    required this.occurredAt,
  });

  final String id;
  final String name;
  final Money amount;
  final ActivityStatus status;
  final DateTime occurredAt;
}

class Account {
  const Account({
    required this.customer,
    required this.balance,
    required this.card,
    required this.activity,
  });

  final Customer customer;
  final Money balance;
  final PaymentCard card;

  /// Newest first.
  final List<Activity> activity;
}
