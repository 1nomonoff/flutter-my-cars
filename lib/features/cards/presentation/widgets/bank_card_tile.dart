import 'package:flutter/material.dart';
import 'package:my_cards/core/constants/app_assets.dart';
import 'package:my_cards/core/constants/card_brand_colors.dart';
import 'package:my_cards/core/utils/card_formatter.dart';
import 'package:my_cards/core/utils/card_masker.dart';
import 'package:my_cards/features/cards/domain/entities/bank_card.dart';

// -- karta kornishi -- 

class BankCardTile extends StatefulWidget {
  const BankCardTile({
    required this.card,
    required this.onDelete,
    super.key,
  });

  final BankCard card;
  final VoidCallback onDelete;

  @override
  State<BankCardTile> createState() => _BankCardTileState();
}

class _BankCardTileState extends State<BankCardTile> {
  static const _viewPassword = '1234';

  bool _revealed = false;

  Future<void> _toggleNumberVisibility() async {
    if (_revealed) {
      setState(() => _revealed = false);
      return;
    }

    final ok = await _askPassword(context);
    if (ok == true && mounted) {
      setState(() => _revealed = true);
    }
  }

  Future<bool?> _askPassword(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => const _CardViewPasswordDialog(
        correctPassword: _viewPassword,
      ),
    );
  }

  String get _displayNumber {
    if (_revealed && widget.card.cardNumber.isNotEmpty) {
      return CardFormatter.formatNumber(widget.card.cardNumber);
    }
    return CardMasker.mask(widget.card.last4);
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgPath = AppAssets.backgroundOf(card.brand);
    final gradientColors = CardBrandColors.gradientOf(
      card.brand,
      isDark: isDark,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: CardBrandColors.of(card.brand).withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: AppAssets.cardAspectRatio,
        child: Container(
          padding: const EdgeInsets.all(18),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.brand.label.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                        if (card.isVirtual) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Virtual karta',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: widget.onDelete,
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _displayNumber,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: _toggleNumberVisibility,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        _revealed
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KARTA EGASI',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 10,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          card.holderName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'AMAL QILISH',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        card.expiry,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}



// karta raqamini toliq korish visibility tugmasi 
class _CardViewPasswordDialog extends StatefulWidget {
  const _CardViewPasswordDialog({required this.correctPassword});

  final String correctPassword;

  @override
  State<_CardViewPasswordDialog> createState() =>
      _CardViewPasswordDialogState();
}

class _CardViewPasswordDialogState extends State<_CardViewPasswordDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text == widget.correctPassword) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _error = 'Parol noto\'g\'ri');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Parolni kiriting'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Karta raqamini to\'liq ko\'rish uchun parol kerak.'),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            obscureText: true,
            keyboardType: TextInputType.number,
            autofocus: true,
            maxLength: 4,
            decoration: InputDecoration(
              labelText: 'Parol',
              hintText: '••••',
              counterText: '',
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Bekor qilish'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Ko\'rish'),
        ),
      ],
    );
  }
}
