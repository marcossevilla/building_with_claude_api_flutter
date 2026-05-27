import 'package:anthropic_repository/anthropic_repository.dart';

/// {@template chat_result}
/// The result of a chat call.
///
/// Holds the updated [messages] history, any [citations] collected from
/// the assistant's text blocks, and [fileOutputIds] for any files produced
/// by code execution.
/// {@endtemplate}
class ChatResult {
  /// {@macro chat_result}
  const ChatResult({
    required this.messages,
    required this.citations,
    this.fileOutputIds = const [],
  });

  /// The full conversation history after the assistant's reply,
  /// including any intermediate tool-use turns.
  final List<InputMessage> messages;

  /// Citations collected from [TextBlock]s in the assistant's response.
  final List<Citation> citations;

  /// File IDs produced by code execution tool runs.
  final List<String> fileOutputIds;
}
