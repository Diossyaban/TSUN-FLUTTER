import 'package:employee/core/utils/formatters.dart';
import 'package:employee/core/utils/iso_week.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  test('money is grouped like number_format', () {
    expect(Formatters.money(1250000000), '1.250.000.000');
    expect(Formatters.money(null), '—');
  });

  test('amount prefixes the currency', () {
    expect(Formatters.amount('IDR', 480000000), 'IDR 480.000.000');
    expect(Formatters.amount(null, 10), 'IDR 10');
  });

  test('percent keeps at most two decimals', () {
    expect(Formatters.percent(12.5), '12,5%');
    expect(Formatters.percent(10), '10%');
  });

  test('dates use the Indonesian month names', () {
    expect(Formatters.date(DateTime(2026, 11, 30)), '30 Nov 2026');
    expect(Formatters.monthYear(DateTime(2026, 11)), 'November 2026');
  });

  test('coordinates always show six decimals', () {
    expect(
      Formatters.coordinates(-6.22792, 106.806232),
      '-6.227920, 106.806232',
    );
    expect(Formatters.coordinates(null, null), '—');
  });

  test('distance switches to kilometres above 1 km', () {
    expect(Formatters.distance(87.4), '87 m');
    expect(Formatters.distance(1500), '1.50 km');
  });

  test('week of year matches the ISO calendar for 2026', () {
    expect(IsoWeek.weekOfYear(DateTime(2026, 1, 4)), 1);
    expect(IsoWeek.weekOfYear(DateTime(2026, 12, 31)), 53);
  });
}
