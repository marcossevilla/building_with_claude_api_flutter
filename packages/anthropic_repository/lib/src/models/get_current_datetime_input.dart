import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';

part 'get_current_datetime_input.g.dart';

/// The default [DateFormat] pattern used when no format is specified.
const _defaultDateFormat = 'yyyy-MM-dd HH:mm:ss';

/// {@template get_current_datetime_input}
/// Input model for the `get_current_datetime` tool.
///
/// [dateFormat] accepts any pattern supported by [DateFormat] from the `intl`
/// package (e.g. `'yyyy-MM-dd HH:mm:ss'`, `'MMMM d, yyyy'`, `'jm'`).
/// {@endtemplate}
@JsonSerializable()
class GetCurrentDatetimeInput {
  /// {@macro get_current_datetime_input}
  const GetCurrentDatetimeInput({
    this.dateFormat = _defaultDateFormat,
  });

  /// Creates a [GetCurrentDatetimeInput] from a JSON [map].
  factory GetCurrentDatetimeInput.fromJson(Map<String, dynamic> map) =>
      _$GetCurrentDatetimeInputFromJson(map);

  /// A [DateFormat] pattern string specifying the format of the returned
  /// datetime (e.g. `'yyyy-MM-dd HH:mm:ss'`).
  @JsonKey(name: 'date_format', defaultValue: _defaultDateFormat)
  final String dateFormat;

  /// Returns a [DateFormat] instance built from [dateFormat].
  DateFormat get formatter => DateFormat(dateFormat);

  /// Converts this input to a JSON map.
  Map<String, dynamic> toJson() => _$GetCurrentDatetimeInputToJson(this);
}
