import 'package:anthropic_repository/anthropic_repository.dart';

/// {@template chat_result}
/// The result of a [AnthropicRepository.chat] call.
///
/// Holds the updated [messages] history and any [citations] collected from
/// the assistant's text blocks.
/// {@endtemplate}
class ChatResult {
  /// {@macro chat_result}
  const ChatResult({required this.messages, required this.citations});

  /// The full conversation history after the assistant's reply,
  /// including any intermediate tool-use turns.
  final List<InputMessage> messages;

  /// Citations collected from [TextBlock]s in the assistant's response.
  final List<Citation> citations;
}
