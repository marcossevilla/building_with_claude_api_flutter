import 'package:json_annotation/json_annotation.dart';

part 'add_duration_to_datetime_input.g.dart';

/// {@template add_duration_to_datetime_input}
/// Input model for the `add_duration_to_datetime` tool.
/// {@endtemplate}
@JsonSerializable()
class AddDurationToDatetimeInput {
  /// {@macro add_duration_to_datetime_input}
  const AddDurationToDatetimeInput({
    this.datetime,
    this.days = 0,
    this.hours = 0,
    this.minutes = 0,
    this.seconds = 0,
  });

  /// Creates an [AddDurationToDatetimeInput] from a JSON [map].
  factory AddDurationToDatetimeInput.fromJson(Map<String, dynamic> map) =>
      _$AddDurationToDatetimeInputFromJson(map);

  /// The starting datetime string in ISO 8601 format.
  ///
  /// Defaults to the current datetime when null or empty.
  final String? datetime;

  /// Number of days to add (can be negative to subtract).
  @JsonKey(defaultValue: 0)
  final int days;

  /// Number of hours to add (can be negative to subtract).
  @JsonKey(defaultValue: 0)
  final int hours;

  /// Number of minutes to add (can be negative to subtract).
  @JsonKey(defaultValue: 0)
  final int minutes;

  /// Number of seconds to add (can be negative to subtract).
  @JsonKey(defaultValue: 0)
  final int seconds;

  /// Converts this input to a JSON map.
  Map<String, dynamic> toJson() => _$AddDurationToDatetimeInputToJson(this);
}
