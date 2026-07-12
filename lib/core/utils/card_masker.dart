abstract final class CardMasker {
  /// maskalash **** **** **** 1234
  static String mask(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '**** **** **** ****';
    final last4 = digits.length <= 4
        ? digits.padLeft(4, '*')
        : digits.substring(digits.length - 4);
    return '**** **** **** $last4';
  }

  static String last4(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return digits;
    return digits.substring(digits.length - 4);
  }
}
