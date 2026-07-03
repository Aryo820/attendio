import 'package:intl/intl.dart';

/// Utilitas format tanggal & jam agar konsisten dengan format API.
class DateFormatter {
  DateFormatter._();

  /// Format tanggal API: `YYYY-MM-DD`.
  static String apiDate(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  /// Format jam API: `HH:mm`.
  static String apiTime(DateTime time) => DateFormat('HH:mm').format(time);

  /// Tanggal untuk tampilan, mis. `Kamis, 03 Juli 2026`.
  static String displayDate(DateTime date) =>
      DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(date);

  /// Parsing string `YYYY-MM-DD` (aman, mengembalikan null bila gagal).
  static DateTime? tryParse(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
