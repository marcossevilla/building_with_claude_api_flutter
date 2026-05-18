/// {@template chat_stream_event}
/// A sealed class representing the distinct events that can be emitted during
/// a streaming chat response, mirroring the chunk types from the Anthropic
/// streaming API:
///
/// - `text` → a text delta fragment
/// - `toolCallStart` → the model is beginning a tool call (carries the name)
/// - `inputJson` → a partial JSON fragment for the current tool's input
/// - `blockStop` → a content block has finished streaming
/// {@endtemplate}
sealed class ChatStreamEvent {
  /// {@macro chat_stream_event}
  const ChatStreamEvent();

  /// A plain-text delta fragment from the assistant.
  const factory ChatStreamEvent.text(String text) = ChatStreamTextEvent;

  /// The model has started a tool call with the given [name].
  const factory ChatStreamEvent.toolCallStart(String name) =
      ChatStreamToolCallStartEvent;

  /// A partial JSON fragment belonging to the current tool's input.
  const factory ChatStreamEvent.inputJson(String partialJson) =
      ChatStreamInputJsonEvent;

  /// The current content block has finished streaming.
  const factory ChatStreamEvent.blockStop() = ChatStreamBlockStopEvent;
}

/// A [ChatStreamEvent] carrying a text delta.
final class ChatStreamTextEvent extends ChatStreamEvent {
  /// Creates a [ChatStreamTextEvent] with the given [text].
  const ChatStreamTextEvent(this.text);

  /// The text delta fragment.
  final String text;
}

/// A [ChatStreamEvent] signalling the start of a tool call.
final class ChatStreamToolCallStartEvent extends ChatStreamEvent {
  /// Creates a [ChatStreamToolCallStartEvent] with the tool [name].
  const ChatStreamToolCallStartEvent(this.name);

  /// The name of the tool being called.
  final String name;
}

/// A [ChatStreamEvent] carrying a partial JSON fragment for a tool's input.
final class ChatStreamInputJsonEvent extends ChatStreamEvent {
  /// Creates a [ChatStreamInputJsonEvent] with the given [partialJson].
  const ChatStreamInputJsonEvent(this.partialJson);

  /// The partial JSON string for the tool input being streamed.
  final String partialJson;
}

/// A [ChatStreamEvent] signalling that a content block has finished streaming.
final class ChatStreamBlockStopEvent extends ChatStreamEvent {
  /// Creates a [ChatStreamBlockStopEvent].
  const ChatStreamBlockStopEvent();
}
