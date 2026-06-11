import 'package:intl/intl.dart';

class DateFormatter {
  static String friendly(String? raw) {
    if (raw == null || raw.isEmpty || raw == 'null') return '-';
    final value = DateTime.tryParse(raw);
    return value == null ? raw : DateFormat('dd MMM yyyy').format(value);
  }
}
