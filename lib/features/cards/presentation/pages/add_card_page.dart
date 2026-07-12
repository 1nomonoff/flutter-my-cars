import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:my_cards/core/constants/app_assets.dart';
import 'package:my_cards/core/constants/card_brand_colors.dart';
import 'package:my_cards/core/errors/app_exception.dart';
import 'package:my_cards/core/utils/app_toast.dart';
import 'package:my_cards/core/utils/card_brand_detector.dart';
import 'package:my_cards/core/utils/card_formatter.dart';
import 'package:my_cards/core/utils/expiry_validator.dart';
import 'package:my_cards/core/utils/luhn_validator.dart';
import 'package:my_cards/features/cards/presentation/controllers/cards_controller.dart';
import 'package:my_cards/features/cards/presentation/widgets/card_brand_icon.dart';

class AddCardPage extends HookConsumerWidget {
  const AddCardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numberController = useTextEditingController();
    final expiryController = useTextEditingController();
    final holderController = useTextEditingController();
    final cvvController = useTextEditingController();

    final numberError = useState<String?>(null);
    final expiryError = useState<String?>(null);
    final holderError = useState<String?>(null);
    final isVirtual = useState(false);
    final isSaving = useState(false);
    final numberText = useState('');
    final expiryText = useState('');
    final holderText = useState('');

    useEffect(() {
      void onNumber() => numberText.value = numberController.text;
      void onExpiry() => expiryText.value = expiryController.text;
      void onHolder() => holderText.value = holderController.text;
      numberController.addListener(onNumber);
      expiryController.addListener(onExpiry);
      holderController.addListener(onHolder);
      return () {
        numberController.removeListener(onNumber);
        expiryController.removeListener(onExpiry);
        holderController.removeListener(onHolder);
      };
    }, [numberController, expiryController, holderController]);

    final brand = CardBrandDetector.detect(numberText.value);
    final showCvv = brand == CardBrand.visa || brand == CardBrand.mastercard;
    final canSubmit = !isSaving.value;

    Future<void> submit() async {
      final number = CardFormatter.digitsOnly(numberText.value);
      final expiry = expiryText.value.trim();
      final holder = holderText.value.trim();

      numberError.value = null;
      expiryError.value = null;
      holderError.value = null;

      var valid = true;
      if (!LuhnValidator.isValid(number)) {
        numberError.value = 'Karta raqami noto\'g\'ri';
        valid = false;
      }
      if (!ExpiryValidator.isValid(expiry)) {
        expiryError.value = 'Sana noto\'g\'ri';
        valid = false;
      }
      if (holder.length < 3) {
        holderError.value = 'Karta egasi ismini kiriting';
        valid = false;
      }
      if (!valid) return;

      isSaving.value = true;
      try {
        await ref
            .read(cardsControllerProvider.notifier)
            .addCard(
              cardNumber: number,
              holderName: holder,
              expiry: expiry,
              isVirtual: isVirtual.value,
            );
        if (context.mounted) {
          Navigator.of(context).pop(true);
        }
      } on AppException catch (e) {
        if (context.mounted) {
          showAppToast(context, message: e.message, type: AppToastType.error);
        }
      } finally {
        isSaving.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Karta qo‘shish')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            _CardPreview(
              number: numberText.value,
              holder: holderText.value,
              expiry: expiryText.value,
              brand: brand,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: numberController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                CardNumberInputFormatter(),
                LengthLimitingTextInputFormatter(19),
              ],
              decoration: InputDecoration(
                labelText: 'Karta raqami',
                hintText: '0000 0000 0000 0000',
                errorText: numberError.value,
                suffixIcon: brand == CardBrand.unknown
                    ? const Icon(Icons.credit_card_outlined)
                    : Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: CardBrandIcon(brand: brand, compact: true),
                      ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 44,
                  minHeight: 24,
                  maxHeight: 28,
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: expiryController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ExpiryInputFormatter(),
                LengthLimitingTextInputFormatter(5),
              ],
              decoration: InputDecoration(
                labelText: 'Amal qilish muddati',
                hintText: 'MM/YY',
                errorText: expiryError.value,
              ),
            ),
            if (showCvv) ...[
              const SizedBox(height: 14),
              TextField(
                controller: cvvController,
                keyboardType: TextInputType.number,
                obscureText: true,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                decoration: const InputDecoration(
                  labelText: 'CVV/CVC',
                  hintText: '•••',
                ),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: holderController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'Karta egasi',
                hintText: 'ISM FAMILIYA',
                errorText: holderError.value,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Virtual karta'),
              subtitle: const Text('Virtual filtrida ko\'rinadi'),
              value: isVirtual.value,
              activeThumbColor: Theme.of(context).colorScheme.primary,
              onChanged: (v) => isVirtual.value = v,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: canSubmit ? submit : null,
              child: isSaving.value
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Kartani saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardPreview extends StatelessWidget {
  const _CardPreview({
    required this.number,
    required this.holder,
    required this.expiry,
    required this.brand,
  });

  final String number;
  final String holder;
  final String expiry;
  final CardBrand brand;

  @override
  Widget build(BuildContext context) {
    final displayNumber = number.isEmpty
        ? '0000 0000 0000 0000'
        : number.padRight(19).trim();
    final displayHolder = holder.isEmpty
        ? 'ISM FAMILIYA'
        : holder.toUpperCase();
    final displayExpiry = expiry.isEmpty ? 'MM/YY' : expiry;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgPath = AppAssets.backgroundOf(brand);
    final gradientColors = CardBrandColors.gradientOf(brand, isDark: isDark);

    return AspectRatio(
      aspectRatio: AppAssets.cardAspectRatio,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: bgPath == null
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors,
                )
              : null,
          image: bgPath == null
              ? null
              : DecorationImage(
                  image: AssetImage(bgPath),
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.18),
                    BlendMode.darken,
                  ),
                ),
          border: isDark
              ? Border.all(color: Colors.white.withValues(alpha: 0.08))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'YANGI KARTA',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              displayNumber,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    displayHolder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  displayExpiry,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
