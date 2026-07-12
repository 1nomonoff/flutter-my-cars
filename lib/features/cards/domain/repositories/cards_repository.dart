import 'package:my_cards/core/utils/card_brand_detector.dart';
import 'package:my_cards/features/cards/domain/entities/bank_card.dart';

abstract class CardsRepository {
  Future<List<BankCard>> getCards();

  Future<BankCard> addCard({
    required String cardNumber,
    required String holderName,
    required String expiry,
    required CardBrand brand,
    required bool isVirtual,
  });

  Future<void> deleteCard(String id);
}
