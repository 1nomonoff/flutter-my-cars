import 'package:my_cards/core/utils/card_brand_detector.dart';

class BankCard {
  const BankCard({
    required this.id,
    required this.last4,
    required this.cardNumber,
    required this.brand,
    required this.holderName,
    required this.expiry,
    required this.isVirtual,
    required this.createdAt,
  });

  final String id;
  final String last4;
  final String cardNumber;
  final CardBrand brand;
  final String holderName;
  final String expiry;
  final bool isVirtual;
  final DateTime createdAt;
}
