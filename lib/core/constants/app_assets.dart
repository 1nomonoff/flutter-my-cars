import 'package:my_cards/core/utils/card_brand_detector.dart';

abstract final class AppAssets {
  // --- Card background PNG ---
  static const uzcardBg = 'assets/images/uzcard_bg.png';
  static const humoBg = 'assets/images/humo_bg.png';
  static const visaBg = 'assets/images/visa_bg.png';
  static const mastercardBg = 'assets/images/mastercard_bg.png';

  /// Background PNG olchami (1200×756) — logo kesilmasligi uchun.
  static const cardAspectRatio = 1200 / 756;

  // --- Card brand SVG logo ---
  static const uzcardLogo = 'assets/svg/uzcard.svg';
  static const humoLogo = 'assets/svg/humo.svg';
  static const visaLogo = 'assets/svg/visa.svg';
  static const mastercardLogo = 'assets/svg/mastercard.svg';

  /// Karta royxatidagi / preview orqa fon rasmi.
  static String? backgroundOf(CardBrand brand) => switch (brand) {
        CardBrand.uzcard => uzcardBg,
        CardBrand.humo => humoBg,
        CardBrand.visa => visaBg,
        CardBrand.mastercard => mastercardBg,
        CardBrand.unknown => null,
      };

  /// Karta qoshishdagi brend SVG logosi.
  static String? logoOf(CardBrand brand) => switch (brand) {
        CardBrand.uzcard => uzcardLogo,
        CardBrand.humo => humoLogo,
        CardBrand.visa => visaLogo,
        CardBrand.mastercard => mastercardLogo,
        CardBrand.unknown => null,
      };
}
