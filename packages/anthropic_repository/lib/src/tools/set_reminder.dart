import 'package:anthropic_repository/src/models/models.dart';
import 'package:anthropic_sdk_dart/anthropic_sdk_dart.dart';

/// A tool definition for [setReminder].
const setReminderTool = Tool(
  name: 'set_reminder',
  description:
      'Set a reminder for a specific date, time, and message. '
      'Notifies the user that the reminder has been scheduled.',
  inputSchema: InputSchema(
    properties: {
      'message': {
        'type': 'string',
        'description': 'The reminder message or task to be remembered.',
      },
      'datetime': {
        'type': 'string',
        'description':
            'The date and time when the reminder should trigger, '
            'in ISO 8601 format (e.g. "2024-01-15T10:30:00").',
      },
    },
    required: ['message', 'datetime'],
  ),
);

/// Sets a reminder described by [input].
String setReminder(SetReminderInput input) {
  return 'Reminder set: "${input.message}" scheduled for ${input.datetime}.';
}
