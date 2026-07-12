import 'package:my_cards/core/errors/app_exception.dart';
import 'package:my_cards/core/utils/card_brand_detector.dart';
import 'package:my_cards/core/utils/card_masker.dart';
import 'package:my_cards/features/cards/data/data_sources/cards_local_datasource.dart';
import 'package:my_cards/features/cards/data/data_sources/cards_mock_datasource.dart';
import 'package:my_cards/features/cards/data/models/bank_card_model.dart';
import 'package:my_cards/features/cards/domain/entities/bank_card.dart';
import 'package:my_cards/features/cards/domain/repositories/cards_repository.dart';
import 'package:uuid/uuid.dart';

class CardsRepositoryImpl implements CardsRepository {
  CardsRepositoryImpl({
    required CardsLocalDataSource localDataSource,
    required CardsMockDataSource mockDataSource,
    Uuid? uuid,
  })  : _local = localDataSource,
        _mock = mockDataSource,
        _uuid = uuid ?? const Uuid();

  final CardsLocalDataSource _local;
  final CardsMockDataSource _mock;
  final Uuid _uuid;

  @override
  Future<List<BankCard>> getCards() {
    return _mock.run(() async {
      final models = await _local.getCards();
      return models.map(_toEntity).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  @override
  Future<BankCard> addCard({
    required String cardNumber,
    required String holderName,
    required String expiry,
    required CardBrand brand,
    required bool isVirtual,
  }) {
    return _mock.run(() async {
      final models = await _local.getCards();
      final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
      final model = BankCardModel(
        id: _uuid.v4(),
        last4: CardMasker.last4(digits),
        cardNumber: digits,
        brand: brand.name,
        holderName: holderName.trim().toUpperCase(),
        expiry: expiry,
        isVirtual: isVirtual,
        createdAt: DateTime.now().toIso8601String(),
      );
      await _local.saveCards([...models, model]);
      return _toEntity(model);
    });
  }

  @override
  Future<void> deleteCard(String id) {
    return _mock.run(() async {
      final models = await _local.getCards();
      final next = models.where((e) => e.id != id).toList();
      if (next.length == models.length) {
        throw const StorageException('Karta topilmadi.');
      }
      await _local.saveCards(next);
    });
  }

  BankCard _toEntity(BankCardModel model) {
    return BankCard(
      id: model.id,
      last4: model.last4,
      cardNumber: model.cardNumber,
      brand: CardBrand.values.firstWhere(
        (b) => b.name == model.brand,
        orElse: () => CardBrand.unknown,
      ),
      holderName: model.holderName,
      expiry: model.expiry,
      isVirtual: model.isVirtual,
      createdAt: DateTime.tryParse(model.createdAt) ?? DateTime.now(),
    );
  }
}
