import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/account_repository.dart';
import '../domain/models.dart';
import 'account_dto.dart';

class MockAccountRepository implements AccountRepository {
  const MockAccountRepository({required this.shouldFail});

  /// Read on every load, so the debug switch works straight away.
  final bool Function() shouldFail;

  static const _asset = 'assets/mock/account.json';
  static const _delay = Duration(milliseconds: 900);

  @override
  Future<Account> load() async {
    await Future<void>.delayed(_delay);
    if (shouldFail()) throw const AccountLoadException();

    final json = jsonDecode(await rootBundle.loadString(_asset));
    return AccountDto.fromJson(
      json as Map<String, dynamic>,
    ).toDomain(now: DateTime.now());
  }
}
