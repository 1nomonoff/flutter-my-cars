enum CardBrand {
  visa,
  mastercard,
  uzcard,
  humo,
  unknown;

  String get label => switch (this) {
        CardBrand.visa => 'Visa',
        CardBrand.mastercard => 'Mastercard',
        CardBrand.uzcard => 'Uzcard',
        CardBrand.humo => 'Humo',
        CardBrand.unknown => 'Karta',
      };
}

abstract final class CardBrandDetector {
  static CardBrand detect(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return CardBrand.unknown;

    // karta qaysi brand kartasi ekanligini BIN orqali tekshirish 
    if (digits.startsWith('8600') ||
        digits.startsWith('5614') ||
        digits.startsWith('6262')) {
      return CardBrand.uzcard;
    }
    if (digits.startsWith('9860')) return CardBrand.humo;

    if (digits.startsWith('4')) return CardBrand.visa;

    if (digits.length >= 2) {
      final prefix2 = int.tryParse(digits.substring(0, 2));
      if (prefix2 != null && prefix2 >= 51 && prefix2 <= 55) {
        return CardBrand.mastercard;
      }
    }
    if (digits.length >= 4) {
      final prefix4 = int.tryParse(digits.substring(0, 4));
      if (prefix4 != null && prefix4 >= 2221 && prefix4 <= 2720) {
        return CardBrand.mastercard;
      }
    }

    return CardBrand.unknown;
  }
}
