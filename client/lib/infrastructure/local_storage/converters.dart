import 'package:drift/drift.dart';

/// Stores instants as UTC ISO-8601 text with a fixed millisecond precision, so
/// that comparing the stored text also compares the instants.
class UtcDateTimeConverter extends TypeConverter<DateTime, String>
    with JsonTypeConverter<DateTime, String> {
  const UtcDateTimeConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb).toUtc();

  @override
  String toSql(DateTime value) => DateTime.fromMillisecondsSinceEpoch(
    value.millisecondsSinceEpoch,
    isUtc: true,
  ).toIso8601String();
}

/// Stores a calendar day as `YYYY-MM-DD`, without any time zone conversion.
class DateConverter extends TypeConverter<DateTime, String>
    with JsonTypeConverter<DateTime, String> {
  const DateConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse('${fromDb}T00:00:00Z');

  @override
  String toSql(DateTime value) => DateTime.utc(
    value.year,
    value.month,
    value.day,
  ).toIso8601String().substring(0, 10);
}
