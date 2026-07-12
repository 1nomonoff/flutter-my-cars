import 'dart:math';

import 'package:my_cards/core/errors/app_exception.dart';

// 600 - 1300 ms oraligida suniy kechikish 
class CardsMockDataSource {
  CardsMockDataSource({Random? random}) : _random = random ?? Random();

  final Random _random;

  Future<T> run<T>(Future<T> Function() action) async {
    await Future<void>.delayed(
      Duration(milliseconds: 600 + _random.nextInt(700)),
    );

    // 15 % da suniy error internet uchun 
    if (_random.nextDouble() < 0.15) {
      throw const NetworkException();
    }

    return action();
  }
}
