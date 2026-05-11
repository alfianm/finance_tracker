import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String formatRupiah(double amount, {String? symbol}) {
    final formatCurrency = NumberFormat.currency(
      locale: symbol == '\$' ? 'en_US' : (symbol == 'S\$' ? 'en_SG' : 'id_ID'),
      symbol: symbol != null ? '$symbol ' : 'Rp ',
      decimalDigits: 0,
    );
    return formatCurrency.format(amount);
  }

  static String formatShortRupiah(double amount, {String? symbol}) {
    final sym = symbol != null ? '$symbol ' : 'Rp ';
    if (amount >= 1000000000) {
      return '$sym${(amount / 1000000000).toStringAsFixed(1)} M';
    } else if (amount >= 1000000) {
      return '$sym${(amount / 1000000).toStringAsFixed(1)} Jt';
    } else {
      return formatRupiah(amount, symbol: symbol);
    }
  }
}
