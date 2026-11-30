import 'package:intl/intl.dart';

/// Shared date formatting utilities preserving existing API & display formats.
abstract final class DateFormatter {
  static String toApiRangeDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String toIsoDateOnly(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String toDisplayNoticeDate(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date.toLocal());
  }
}
