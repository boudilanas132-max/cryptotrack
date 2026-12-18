import 'package:intl/intl.dart';

class Formatters {
  static String currency(double value, {String symbol = '\$'}) {
    final abs = value.abs();
    int decimals = 2;
    if (abs > 0 && abs < 1) {
      decimals = 4;
    } else if (abs > 0 && abs < 0.01) {
      decimals = 6;
    }
    final formatted = NumberFormat.currency(
      locale: 'en_US',
      symbol: symbol,
      decimalDigits: decimals,
    ).format(value);
    return formatted;
  }

  static String compactCurrency(double value) {
    if (value >= 1e12) return '\$${(value / 1e12).toStringAsFixed(2)} T';
    if (value >= 1e9) return '\$${(value / 1e9).toStringAsFixed(2)} Md';
    if (value >= 1e6) return '\$${(value / 1e6).toStringAsFixed(2)} M';
    if (value >= 1e3) return '\$${(value / 1e3).toStringAsFixed(1)} K';
    return currency(value);
  }

  static String percentage(double value) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(2)}%';
  }

  static String quantity(double value) {
    if (value == 0) return '0';
    if (value >= 1) return value.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
    return value.toStringAsFixed(8).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String dateTime(DateTime dt) {
    final local = dt.toLocal();
    return DateFormat('dd/MM/yyyy HH:mm').format(local);
  }
}
