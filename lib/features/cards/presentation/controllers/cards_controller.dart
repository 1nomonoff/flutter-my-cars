import 'package:my_cards/core/errors/app_exception.dart';
import 'package:my_cards/core/utils/card_brand_detector.dart';
import 'package:my_cards/features/cards/domain/entities/bank_card.dart';
import 'package:my_cards/features/cards/presentation/controllers/cards_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cards_controller.g.dart';

enum CardsFilter { all, virtual, local, international }

@riverpod
class CardsController extends _$CardsController {
  @override
  Future<List<BankCard>> build() {
    return ref.read(cardsRepositoryProvider).getCards();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(cardsRepositoryProvider).getCards(),
    );
  }

  Future<void> addCard({
    required String cardNumber,
    required String holderName,
    required String expiry,
    required bool isVirtual,
  }) async {
    final brand = CardBrandDetector.detect(cardNumber);
    try {
      await ref.read(cardsRepositoryProvider).addCard(
            cardNumber: cardNumber,
            holderName: holderName,
            expiry: expiry,
            brand: brand,
            isVirtual: isVirtual,
          );
      await refresh();
    } on AppException {
      rethrow;
    }
  }

  Future<void> deleteCard(String id) async {
    try {
      await ref.read(cardsRepositoryProvider).deleteCard(id);
      await refresh();
    } on AppException {
      rethrow;
    }
  }
}

@riverpod
class CardsFilterController extends _$CardsFilterController {
  @override
  CardsFilter build() => CardsFilter.all;

  void setFilter(CardsFilter filter) => state = filter;
}

@riverpod
List<BankCard> filteredCards(Ref ref) {
  final filter = ref.watch(cardsFilterControllerProvider);
  final cards = ref.watch(cardsControllerProvider).value ?? const <BankCard>[];

  return switch (filter) {
    CardsFilter.all => cards,
    CardsFilter.virtual => cards.where((c) => c.isVirtual).toList(),
    CardsFilter.local => cards
        .where(
          (c) => c.brand == CardBrand.uzcard || c.brand == CardBrand.humo,
        )
        .toList(),
    CardsFilter.international => cards
        .where(
          (c) => c.brand == CardBrand.visa || c.brand == CardBrand.mastercard,
        )
        .toList(),
  };
}
