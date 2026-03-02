import 'package:intl/intl.dart';

class AppFormatters {
  static final _currencyFormatter = NumberFormat('#,##0.00', 'en_US');
  static final _dateFormatter = DateFormat('EEEE dd/MM/yyyy');
  static final _dayName = DateFormat('EEEE');

  static String formatCurrency(double amount) =>
      _currencyFormatter.format(amount);

  static String formatDate(DateTime date) =>
      _dateFormatter.format(date).toUpperCase();

  static String formatDayName(DateTime date) =>
      _dayName.format(date).toUpperCase();

  static double parseAmount(String value) =>
      double.tryParse(value.replaceAll(',', '')) ?? 0.0;
}
