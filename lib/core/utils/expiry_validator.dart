abstract final class ExpiryValidator {
  /// [expiry] expected as `MM/YY`.
  static bool isValid(String expiry) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(expiry.trim());
    if (match == null) return false;

    final month = int.tryParse(match.group(1)!);
    final year = int.tryParse(match.group(2)!);
    if (month == null || year == null) return false;
    if (month < 1 || month > 12) return false;

    final now = DateTime.now();
    final fullYear = 2000 + year;
    // Card is valid through the end of the expiry month.
    final lastValidDay = DateTime(fullYear, month + 1, 0);
    return !lastValidDay.isBefore(DateTime(now.year, now.month, now.day));
  }
}
