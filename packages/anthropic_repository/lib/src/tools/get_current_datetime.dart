import 'package:anthropic_repository/src/models/models.dart';
import 'package:anthropic_sdk_dart/anthropic_sdk_dart.dart';

/// A tool definition for [getCurrentDatetime].
const getCurrentDatetimeTool = Tool(
  name: 'get_current_datetime',
  description: 'Get the current date and time formatted (yyyy-MM-dd HH:mm:ss)',
  inputSchema: InputSchema(
    properties: {
      'date_format': {
        'type': 'string',
        'description':
            'A DateFormat pattern string specifying the format of the returned '
            'datetime (e.g. yyyy-MM-dd HH:mm:ss, MMMM d yyyy, jm).',
        'default': 'yyyy-MM-dd HH:mm:ss',
      },
    },
    required: [],
  ),
);

/// Gets the current date and time formatted according to [input].
String getCurrentDatetime([
  GetCurrentDatetimeInput input = const GetCurrentDatetimeInput(),
]) {
  return input.formatter.format(DateTime.now());
}
