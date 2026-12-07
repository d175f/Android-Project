import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _number = NumberFormat('#,##0', 'en_US');

  static String money(double value) {
    final String sign = value < 0 ? '−' : '';
    final String number = _number
        .format(value.abs().round())
        .replaceAll(',', ' ');
    return '$sign$number ₸';
  }

  static String date(DateTime d) => DateFormat('d MMM yyyy').format(d);

  static String shortDate(DateTime d) => DateFormat('d MMM').format(d);

  static String weekday(DateTime d) => DateFormat('EEE, d MMM').format(d);

  static String dateRange(DateTime from, DateTime to) =>
      '${shortDate(from)} – ${date(to)}';

  static String plural(int count, String one, [String? many]) =>
      '$count ${count == 1 ? one : (many ?? '${one}s')}';

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
