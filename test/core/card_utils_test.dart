import 'package:flutter_test/flutter_test.dart';
import 'package:my_cards/core/utils/card_brand_detector.dart';
import 'package:my_cards/core/utils/card_masker.dart';
import 'package:my_cards/core/utils/luhn_validator.dart';

void main() {
  group('CardBrandDetector', () {
    test('detects Uzcard BINs including 5614 and 6262', () {
      expect(CardBrandDetector.detect('8600123412341234'), CardBrand.uzcard);
      expect(CardBrandDetector.detect('5614681012341234'), CardBrand.uzcard);
      expect(CardBrandDetector.detect('6262123412341234'), CardBrand.uzcard);
    });

    test('detects Humo, Visa and Mastercard', () {
      expect(CardBrandDetector.detect('9860123412341234'), CardBrand.humo);
      expect(CardBrandDetector.detect('4111111111111111'), CardBrand.visa);
      expect(CardBrandDetector.detect('5555555555554444'), CardBrand.mastercard);
    });

    test('returns unknown for unmatched prefix', () {
      expect(CardBrandDetector.detect('9999123412341234'), CardBrand.unknown);
    });
  });

  group('LuhnValidator', () {
    test('accepts a valid Visa test number', () {
      expect(LuhnValidator.isValid('4111111111111111'), isTrue);
    });

    test('rejects an invalid number', () {
      expect(LuhnValidator.isValid('4111111111111112'), isFalse);
    });

    test('rejects too short input', () {
      expect(LuhnValidator.isValid('41111'), isFalse);
    });
  });

  group('CardMasker', () {
    test('masks full card number to last 4', () {
      expect(
        CardMasker.mask('4111111111111111'),
        '**** **** **** 1111',
      );
    });

    test('extracts last4', () {
      expect(CardMasker.last4('8600123412341234'), '1234');
    });
  });
}
