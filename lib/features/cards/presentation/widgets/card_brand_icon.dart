import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_cards/core/constants/app_assets.dart';
import 'package:my_cards/core/constants/card_brand_colors.dart';
import 'package:my_cards/core/utils/card_brand_detector.dart';

class CardBrandIcon extends StatelessWidget {
  const CardBrandIcon({
    required this.brand,
    this.compact = false,
    super.key,
  });

  final CardBrand brand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final logoPath = AppAssets.logoOf(brand);

    // Uzcard SVG (207×280) — inputda balandlikni cheklaymiz
    final iconHeight = compact
        ? (brand == CardBrand.uzcard ? 22.0 : 14.0)
        : 24.0;
    final iconWidth = compact
        ? (brand == CardBrand.uzcard ? 18.0 : 32.0)
        : 48.0;
    final boxHeight = compact ? 24.0 : 36.0;
    final boxWidth = compact ? 40.0 : 56.0;

    if (logoPath == null) {
      return Icon(
        Icons.credit_card_outlined,
        size: compact ? 20 : 28,
        color: CardBrandColors.of(brand),
      );
    }

    final logo = SizedBox(
      width: iconWidth,
      height: iconHeight,
      child: SvgPicture.asset(
        logoPath,
        fit: BoxFit.contain,
        alignment: Alignment.center,
      ),
    );

    if (compact) {
      return SizedBox(
        width: boxWidth,
        height: boxHeight,
        child: Center(child: logo),
      );
    }

    return Container(
      width: boxWidth,
      height: boxHeight,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(6),
      ),
      child: logo,
    );
  }
}
