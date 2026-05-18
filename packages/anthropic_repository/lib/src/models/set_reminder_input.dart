import 'package:json_annotation/json_annotation.dart';

part 'set_reminder_input.g.dart';

/// {@template set_reminder_input}
/// Input model for the `set_reminder` tool.
/// {@endtemplate}
@JsonSerializable()
class SetReminderInput {
  /// {@macro set_reminder_input}
  const SetReminderInput({
    required this.message,
    required this.datetime,
  });

  /// Creates a [SetReminderInput] from a JSON [map].
  factory SetReminderInput.fromJson(Map<String, dynamic> map) =>
      _$SetReminderInputFromJson(map);

  /// The reminder message or task to be remembered.
  final String message;

  /// The date and time when the reminder should trigger, in ISO 8601 format.
  final String datetime;

  /// Converts this input to a JSON map.
  Map<String, dynamic> toJson() => _$SetReminderInputToJson(this);
}
