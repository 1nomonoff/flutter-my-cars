import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:my_cards/app/theme/app_theme.dart';
import 'package:my_cards/app/theme/theme_mode_controller.dart';
import 'package:my_cards/core/errors/app_exception.dart';
import 'package:my_cards/core/utils/app_toast.dart';
import 'package:my_cards/features/cards/presentation/controllers/cards_controller.dart';
import 'package:my_cards/features/cards/presentation/pages/add_card_page.dart';
import 'package:my_cards/features/cards/presentation/widgets/bank_card_tile.dart';
import 'package:my_cards/features/cards/presentation/widgets/cards_empty_view.dart';
import 'package:my_cards/features/cards/presentation/widgets/cards_state_views.dart';

class CardsPage extends ConsumerWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCards = ref.watch(cardsControllerProvider);
    final filter = ref.watch(cardsFilterControllerProvider);
    final filtered = ref.watch(filteredCardsProvider);
    final isDark = ref.watch(themeModeControllerProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Kartalarim'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              tooltip: isDark ? 'Yorug\' rejim' : 'Qorong\'u rejim',
              onPressed: () =>
                  ref.read(themeModeControllerProvider.notifier).toggle(),
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          _FilterChips(
            selected: filter,
            onSelected: (value) {
              ref.read(cardsFilterControllerProvider.notifier).setFilter(value);
            },
          ),
          Expanded(
            child: asyncCards.when(
              loading: () => const CardsLoadingView(),
              error: (error, _) => CardsErrorView(
                message: error is AppException
                    ? error.message
                    : 'Kartalarni yuklashda xatolik yuz berdi.',
                onRetry: () =>
                    ref.read(cardsControllerProvider.notifier).refresh(),
              ),
              data: (cards) {
                if (cards.isEmpty) {
                  return CardsEmptyView(
                    onAddPressed: () => _openAddCard(context),
                  );
                }
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'Ushbu filtr bo\'yicha kartalar yo\'q',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: isDark
                                ? AppColorsDark.textSecondary
                                : AppColors.textSecondary,
                          ),
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(cardsControllerProvider.notifier).refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                    itemCount: filtered.length,
                    itemBuilder: (_, index) {
                      final card = filtered[index];
                      return BankCardTile(
                        card: card,
                        onDelete: () => _confirmDelete(context, ref, card.id),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: asyncCards.maybeWhen(
        data: (cards) => cards.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _openAddCard(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Karta qo\'shish'),
                  ),
                ),
              ),
        orElse: () => null,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 1,
        onDestinationSelected: (_) {},
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Asosiy',
          ),
          NavigationDestination(
            icon: Icon(Icons.credit_card_outlined),
            selectedIcon: Icon(Icons.credit_card),
            label: 'Kartalarim',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz),
            label: 'O\'tkazmalar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Future<void> _openAddCard(BuildContext context) async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddCardPage()),
    );
    if (added == true && context.mounted) {
      showAppToast(
        context,
        message: 'Karta muvaffaqiyatli qo\'shildi',
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.error.withValues(alpha: 0.12),
              child: const Icon(Icons.delete_outline, color: AppColors.error),
            ),
            const SizedBox(height: 16),
            Text(
              'Kartani o\'chirish',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ushbu kartani o\'chirishni tasdiqlaysizmi?',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('O\'chirish'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Bekor qilish'),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(cardsControllerProvider.notifier).deleteCard(id);
      if (context.mounted) {
        showAppToast(
          context,
          message: 'Karta muvaffaqiyatli o\'chirildi',
        );
      }
    } on AppException catch (e) {
      if (context.mounted) {
        showAppToast(
          context,
          message: e.message,
          type: AppToastType.error,
        );
      }
    }
  }
}


// tepada karta filter qismi 
class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.selected,
    required this.onSelected,
  });

  final CardsFilter selected;
  final ValueChanged<CardsFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget chip(String label, CardsFilter value) {
      final isSelected = selected == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (_) => onSelected(value),
          selectedColor: theme.colorScheme.primary,
          labelStyle: TextStyle(
            color: isSelected
                ? Colors.white
                : (isDark ? AppColorsDark.textPrimary : AppColors.textPrimary),
            fontWeight: FontWeight.w600,
          ),
          backgroundColor:
              isDark ? AppColorsDark.chipInactive : AppColors.chipInactive,
          showCheckmark: false,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide.none,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          chip('Hamma kartalar', CardsFilter.all),
          chip('Virtual', CardsFilter.virtual),
          chip('Humo / Uzcard', CardsFilter.local),
          chip('Visa / Mastercard', CardsFilter.international),
        ],
      ),
    );
  }
}
