import 'package:flutter/material.dart';
import 'package:my_cards/app/theme/app_theme.dart';
import 'package:my_cards/core/utils/card_brand_detector.dart';

abstract final class CardBrandColors {
  static const visa = Color(0xFF1A1F71);
  static const mastercard = Color(0xFFEB001B);
  static const uzcard = Color(0xFF0047BB);
  static const humo = Color(0xFFD4AF37);
  static const unknown = AppColors.textSecondary;

  static Color of(CardBrand brand) => switch (brand) {
        CardBrand.visa => visa,
        CardBrand.mastercard => mastercard,
        CardBrand.uzcard => uzcard,
        CardBrand.humo => humo,
        CardBrand.unknown => unknown,
      };

  /// Karta tile / preview uchun fallback gradient (PNG yoq bolganda).
  static List<Color> gradientOf(CardBrand brand, {required bool isDark}) {
    if (isDark) {
      return switch (brand) {
        CardBrand.visa => const [Color(0xFF1A237E), Color(0xFF283593)],
        CardBrand.mastercard => const [Color(0xFF3E1A1A), Color(0xFF5C1A1A)],
        CardBrand.uzcard => const [Color(0xFF0D47A1), Color(0xFF1565C0)],
        CardBrand.humo => const [Color(0xFF1B2E24), Color(0xFF2E4A3A)],
        CardBrand.unknown => const [Color(0xFF283593), AppColorsDark.primary],
      };
    }
    return switch (brand) {
      CardBrand.visa => const [Color(0xFF1A1F71), Color(0xFF3F51B5)],
      CardBrand.mastercard => const [Color(0xFF2C2C2C), Color(0xFF5C1A1A)],
      CardBrand.uzcard => const [Color(0xFF0047BB), Color(0xFF1E88E5)],
      CardBrand.humo => const [Color(0xFF1B2E24), Color(0xFF3D5A45)],
      CardBrand.unknown => const [AppColors.primary, AppColors.secondary],
    };
  }
}
