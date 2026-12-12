/// Small display helpers (no package needed).
class Formatters {
  Formatters._();

  /// 11818619 -> "11 818 619"
  static String thousands(num value) {
    final digits = value.round().abs().toString();
    final buffer = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// 11818619 -> "11.8 M"
  static String compact(num value) {
    if (value >= 1e9) return '${(value / 1e9).toStringAsFixed(1)} B';
    if (value >= 1e6) return '${(value / 1e6).toStringAsFixed(1)} M';
    if (value >= 1e3) return '${(value / 1e3).toStringAsFixed(1)} K';
    return value.toString();
  }

  /// 1234.5 + "EUR" -> "1 234.50 EUR"
  static String money(double value, String currency) {
    final parts = value.abs().toStringAsFixed(2).split('.'); // ["1234", "50"]
    final sign = value < 0 ? '-' : '';
    return '$sign${thousands(int.parse(parts[0]))}.${parts[1]} $currency';
  }

  /// DateTime -> "05/12/2026"
  static String date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}
