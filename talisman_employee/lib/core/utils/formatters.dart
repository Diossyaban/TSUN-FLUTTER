import 'package:intl/intl.dart';

abstract final class Formatters {
  static const _idLocale = 'id';

  static final NumberFormat _decimal = NumberFormat.decimalPattern(_idLocale);
  static final NumberFormat _decimal2 =
      NumberFormat('#,##0.##', _idLocale);

  /// `number_format()` equivalent — thousands separated, no decimals for the
  /// integer part.
  static String money(num? value) {
    if (value == null) return '—';
    return _decimal.format(value);
  }

  static String amount(String? currency, num? value) {
    if (value == null) return '—';
    final cur = (currency == null || currency.isEmpty) ? 'IDR' : currency;
    return '$cur ${_decimal.format(value)}';
  }

  static String percent(num? value) {
    if (value == null) return '—';
    return '${_decimal2.format(value)}%';
  }

  static String date(DateTime? value) {
    if (value == null) return '—';
    return DateFormat('dd MMM yyyy', _idLocale).format(value);
  }

  static String dateTime(DateTime? value) {
    if (value == null) return '—';
    return DateFormat('dd MMM yyyy HH:mm', _idLocale).format(value);
  }

  static String monthYear(DateTime value) =>
      DateFormat('MMMM yyyy', _idLocale).format(value);

  /// API dates are plain `yyyy-MM-dd`.
  static String apiDate(DateTime value) =>
      DateFormat('yyyy-MM-dd').format(value);

  static String? apiDateOrNull(DateTime? value) =>
      value == null ? null : DateFormat('yyyy-MM-dd').format(value);

  static String timeHm(DateTime value) => DateFormat('HH:mm').format(value);

  static String coordinates(double? lat, double? lng) {
    if (lat == null || lng == null) return '—';
    return '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
  }

  static String distance(double meters) {
    if (meters >= 1000) return '${(meters / 1000).toStringAsFixed(2)} km';
    return '${meters.toStringAsFixed(0)} m';
  }
}
