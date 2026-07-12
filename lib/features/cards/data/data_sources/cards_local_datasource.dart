import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_cards/core/errors/app_exception.dart';
import 'package:my_cards/features/cards/data/models/bank_card_model.dart';

// -- ma'lumotlarni xavfsiz saqlash -- 
class CardsLocalDataSource {
  CardsLocalDataSource({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'saved_bank_cards';

  final FlutterSecureStorage _storage;

  Future<List<BankCardModel>> getCards() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => BankCardModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const StorageException();
    }
  }

  Future<void> saveCards(List<BankCardModel> cards) async {
    try {
      final raw = jsonEncode(cards.map((e) => e.toJson()).toList());
      await _storage.write(key: _key, value: raw);
    } catch (_) {
      throw const StorageException();
    }
  }
}
