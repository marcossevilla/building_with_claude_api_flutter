import 'package:anthropic_repository/src/models/models.dart';
import 'package:anthropic_sdk_dart/anthropic_sdk_dart.dart';
import 'package:intl/intl.dart';

/// A tool definition for [addDurationToDatetime].
const addDurationToDatetimeTool = Tool(
  name: 'add_duration_to_datetime',
  description:
      'Add a duration (days, hours, minutes, seconds) to a given date and time '
      'and return the resulting datetime formatted (Y-m-d H:M:S).',
  inputSchema: InputSchema(
    properties: {
      'datetime': {
        'type': 'string',
        'description':
            'The starting datetime string in ISO 8601 format '
            '(e.g. "2024-01-15T10:30:00"). Defaults to the current datetime '
            'when omitted.',
      },
      'days': {
        'type': 'integer',
        'description': 'Number of days to add (can be negative to subtract).',
        'default': 0,
      },
      'hours': {
        'type': 'integer',
        'description': 'Number of hours to add (can be negative to subtract).',
        'default': 0,
      },
      'minutes': {
        'type': 'integer',
        'description':
            'Number of minutes to add (can be negative to subtract).',
        'default': 0,
      },
      'seconds': {
        'type': 'integer',
        'description':
            'Number of seconds to add (can be negative to subtract).',
        'default': 0,
      },
    },
    required: [],
  ),
);

/// Adds the duration described by [input] to a base datetime and returns the
/// result as a formatted string.
///
/// The base datetime is taken from [AddDurationToDatetimeInput.datetime] when
/// provided; otherwise [DateTime.now] is used.
String addDurationToDatetime(AddDurationToDatetimeInput input) {
  final base = (input.datetime != null && input.datetime!.isNotEmpty)
      ? DateTime.parse(input.datetime!)
      : DateTime.now();

  final result = base.add(
    Duration(
      days: input.days,
      hours: input.hours,
      minutes: input.minutes,
      seconds: input.seconds,
    ),
  );

  return DateFormat('yyyy-MM-dd HH:mm:ss').format(result);
}
