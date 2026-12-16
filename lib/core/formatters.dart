import '../domain/models.dart';

/// "USD 1,240.50"
String formatMoney(Money money) {
  final negative = money.minorUnits < 0 ? '-' : '';
  final minor = money.minorUnits.abs();
  final whole = (minor ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  final cents = (minor % 100).toString().padLeft(2, '0');
  return '${money.currency} $negative$whole.$cents';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Today, 08:12", "Yesterday, 08:12", "3 Dec, 08:12" or "3 Dec 2025, 08:12"
String formatWhen(DateTime at, {required DateTime now}) {
  String two(int value) => value.toString().padLeft(2, '0');
  final time = '${two(at.hour)}:${two(at.minute)}';

  // UTC dates, so a daylight saving change cannot shift the day count.
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
  final day = '${at.day} ${_months[at.month - 1]}';

  return switch (days) {
    0 => 'Today, $time',
    1 => 'Yesterday, $time',
    _ when at.year == now.year => '$day, $time',
    _ => '$day ${at.year}, $time',
  };
}

/// "Tariro M." becomes "TM"
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  return parts.take(2).map((part) => part[0].toUpperCase()).join();
}

String greetingFor(DateTime now) => switch (now.hour) {
  < 12 => 'Good morning',
  < 18 => 'Good afternoon',
  _ => 'Good evening',
};
