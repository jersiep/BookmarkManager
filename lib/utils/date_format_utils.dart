import 'package:intl/intl.dart';

abstract final class DateFormatUtils {
  // Chrome stores bookmarks timestamps as microseconds since 1601-01-01 UTC.
  static final DateTime _chromeEpochUtc = DateTime.utc(1601, 1, 1);
  static final Map<String, DateFormat> _shortDateFormats =
      <String, DateFormat>{};
  static final Map<String, DateFormat> _dateTimeFormats =
      <String, DateFormat>{};

  static DateTime? fromChromeWebKitTimestamp(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final micros = int.tryParse(raw.trim());
    if (micros == null || micros <= 0) return null;
    return _chromeEpochUtc.add(Duration(microseconds: micros));
  }

  static String toChromeWebKitTimestamp(DateTime dateTime) {
    final micros = dateTime.toUtc().difference(_chromeEpochUtc).inMicroseconds;
    return (micros < 0 ? 0 : micros).toString();
  }

  static String formatShortDate(DateTime dateTime, String locale) {
    final fmt = _shortDateFormats.putIfAbsent(
      locale,
      () => DateFormat.yMMMd(locale),
    );
    return fmt.format(dateTime.toLocal());
  }

  static String formatDateTime(DateTime dateTime, String locale) {
    final fmt = _dateTimeFormats.putIfAbsent(
      locale,
      () => DateFormat.yMMMd(locale).add_Hm(),
    );
    return fmt.format(dateTime.toLocal());
  }

  static String formatDuration(int? seconds) {
    if (seconds == null || seconds <= 0) return '';
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
}
