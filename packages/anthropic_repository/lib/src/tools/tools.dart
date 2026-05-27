import 'package:anthropic_sdk_dart/anthropic_sdk_dart.dart';

export 'add_duration_to_datetime.dart';
export 'get_current_datetime.dart';
export 'save_article.dart';
export 'set_reminder.dart';
export 'short_article.dart';

/// {@template tool_call}
/// An enumeration of the available tools that the assistant can invoke.
///
/// Each value's [toolName] matches the `name` field on the corresponding
/// [Tool] definition.
/// {@endtemplate}
enum ToolCall {
  /// Gets the current date and time.
  getCurrentDatetime('get_current_datetime'),

  /// Adds a duration to a given datetime.
  addDurationToDatetime('add_duration_to_datetime'),

  /// Sets a reminder for a given datetime.
  setReminder('set_reminder'),

  /// Saves a scholarly journal article.
  saveArticle('save_article'),

  /// Saves a short scholarly journal article.
  shortArticle('short_article')
  ;

  /// {@macro tool_call}
  const ToolCall(this.toolName);

  /// Returns the [ToolCall] whose [toolName] matches [name],
  /// or null if no match is found.
  static ToolCall? tryFromName(String name) {
    for (final tool in values) {
      if (tool.toolName == name) return tool;
    }
    return null;
  }

  /// The name used to identify this tool.
  final String toolName;
}

/// A user-friendly display name for each [ToolCall].
extension ToolCallX on ToolCall {
  String get friendlyName => switch (this) {
    ToolCall.getCurrentDatetime => 'Getting current date & time',
    ToolCall.addDurationToDatetime => 'Calculating date & time',
    ToolCall.setReminder => 'Setting a reminder',
    ToolCall.saveArticle => 'Saving article',
    ToolCall.shortArticle => 'Saving short article',
  };
}
