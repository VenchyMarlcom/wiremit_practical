import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_practical/core/formatters.dart';
import 'package:wiremit_practical/domain/models.dart';

void main() {
  test('formatMoney groups thousands and keeps two decimals', () {
    String usd(int minor) =>
        formatMoney(Money(currency: 'USD', minorUnits: minor));

    expect(usd(124050), 'USD 1,240.50');
    expect(usd(5), 'USD 0.05');
    expect(usd(99999), 'USD 999.99');
    expect(usd(123456789), 'USD 1,234,567.89');
    expect(usd(-10000), 'USD -100.00');
  });

  test('formatWhen describes the day relative to now', () {
    final now = DateTime(2026, 12, 15, 9);

    expect(formatWhen(DateTime(2026, 12, 15, 8, 12), now: now), 'Today, 08:12');
    expect(
      formatWhen(DateTime(2026, 12, 14, 23, 59), now: now),
      'Yesterday, 23:59',
    );
    expect(formatWhen(DateTime(2026, 12, 3, 7, 5), now: now), '3 Dec, 07:05');
    expect(
      formatWhen(DateTime(2025, 12, 3, 7, 5), now: now),
      '3 Dec 2025, 07:05',
    );
  });

  test('initialsOf takes the first two words', () {
    expect(initialsOf('Tariro M.'), 'TM');
    expect(initialsOf(' Rudo '), 'R');
    expect(initialsOf(''), '');
  });

  test('greetingFor follows the time of day', () {
    expect(greetingFor(DateTime(2026, 1, 1, 11, 59)), 'Good morning');
    expect(greetingFor(DateTime(2026, 1, 1, 12)), 'Good afternoon');
    expect(greetingFor(DateTime(2026, 1, 1, 18)), 'Good evening');
  });
}
