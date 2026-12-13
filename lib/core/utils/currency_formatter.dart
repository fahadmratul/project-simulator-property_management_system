import 'package:intl/intl.dart';

class CurrencyFormatter {
  // Format numbers to BDT/Lakh/Crore format or standard currency
  static String format(double amount, {String symbol = '৳'}) {
    if (amount >= 10000000) {
      double crore = amount / 10000000;
      return '$symbol ${crore.toStringAsFixed(crore.truncateToDouble() == crore ? 0 : 2)} Crore';
    } else if (amount >= 100000) {
      double lakh = amount / 100000;
      return '$symbol ${lakh.toStringAsFixed(lakh.truncateToDouble() == lakh ? 0 : 2)} Lakh';
    } else {
      final formatter = NumberFormat('#,##,###');
      return '$symbol ${formatter.format(amount)}';
    }
  }

  static String formatFull(double amount, {String symbol = '৳'}) {
    final formatter = NumberFormat('#,##,###');
    return '$symbol ${formatter.format(amount)}';
  }

  static String formatPricePerSqft(double price, double size, {String unit = 'sqft'}) {
    if (size <= 0) return 'N/A';
    double perUnit = price / size;
    return '৳ ${NumberFormat('#,##,###').format(perUnit.round())} / $unit';
  }
}
