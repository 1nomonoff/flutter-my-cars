import 'package:flutter/material.dart';
import 'package:my_cards/app/theme/app_theme.dart';

// -- kartalar listi bosh bolganda korinadigan UI 
class CardsEmptyView extends StatelessWidget {
  const CardsEmptyView({required this.onAddPressed, super.key});

  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: const Offset(-18, -10),
                  child: _EmptyCard(
                    color: isDark
                        ? AppColorsDark.chipInactive
                        : Colors.grey.shade300,
                  ),
                ),
                Transform.translate(
                  offset: const Offset(18, 10),
                  child: _EmptyCard(
                    color:
                        isDark ? AppColorsDark.surface : Colors.grey.shade200,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Hozircha kartalar mavjud emas',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Yangi kartani qo\'shib, undan foydalanishni boshlang',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColorsDark.textSecondary
                        : AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAddPressed,
              icon: const Icon(Icons.add),
              label: const Text('Karta qo\'shish'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 140,
      height: 88,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColorsDark.border : Colors.white,
          width: 2,
        ),
      ),
    );
  }
}
