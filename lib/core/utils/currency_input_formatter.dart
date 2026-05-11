import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// TextInputFormatter that automatically formats numbers as Rupiah
/// while the user is typing.
///
/// Example: typing "50000" will display "50.000"
class CurrencyInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Allow empty
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Strip all non-digit characters
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final number = int.tryParse(digitsOnly);
    if (number == null) return oldValue;

    final formatted = _formatter.format(number);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  /// Parses the formatted text back to a double value.
  /// e.g. "1.500.000" → 1500000.0
  static double parse(String formattedText) {
    if (formattedText.isEmpty) return 0;
    final cleaned = formattedText.replaceAll(RegExp(r'[^\d]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  /// Formats a numeric value to the Rupiah text format.
  /// e.g. 1500000.0 → "1.500.000"
  static String format(double value) {
    final formatter = NumberFormat.decimalPattern('id_ID');
    return formatter.format(value.toInt());
  }
}
