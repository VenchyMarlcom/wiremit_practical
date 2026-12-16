import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Writes assets/mock/account.json. The fixed seed gives the same 1,000
/// activity items every time.
///
/// Run from the project root: dart run tool/generate_mock_data.dart
void main() {
  const seed = 4417;
  const count = 1000;
  const names = [
    'Tariro M.', 'Tendai C.', 'Chipo N.', 'Farai D.', 'Nyasha K.', //
    'Kudzai S.', 'Rutendo P.', 'Tinashe G.', 'Blessing Z.', 'Simba H.',
  ];
  final random = Random(seed);

  String nextStatus() => switch (random.nextInt(100)) {
    < 80 => 'paid',
    < 88 => 'pending',
    < 95 => 'failed',
    _ => 'cancelled',
  };

  var minutesAgo = 12;
  final activity = <Map<String, Object>>[
    {
      'id': 'act_0001',
      'name': 'Tariro M.',
      'amountMinor': 10000,
      'status': 'pending',
      'minutesAgo': minutesAgo,
    },
    for (var i = 2; i <= count; i++)
      {
        'id': 'act_${i.toString().padLeft(4, '0')}',
        'name': names[random.nextInt(names.length)],
        'amountMinor': 500 + random.nextInt(49500),
        'status': nextStatus(),
        'minutesAgo': minutesAgo += 30 + random.nextInt(720),
      },
  ];

  final account = {
    'customer': {'fullName': 'Rudo Moyo', 'maskedPhone': '+263 77 *** 4567'},
    'balance': {'currency': 'USD', 'amountMinor': 124050},
    'card': {
      'name': 'Wiremit Visa',
      'network': 'VISA',
      'number': '4000 0000 0000 4417',
      'lastFour': '4417',
      'expiry': '08/29',
    },
    'activity': activity,
  };

  File('assets/mock/account.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(jsonEncode(account));
  stdout.writeln('Wrote ${activity.length} activity items');
}
