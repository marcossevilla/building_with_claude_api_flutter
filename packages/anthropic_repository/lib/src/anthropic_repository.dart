import 'package:anthropic_sdk_dart/anthropic_sdk_dart.dart';

/// {@template anthropic_model}
/// An enumeration of the available Anthropic models for chat interactions.
/// {@endtemplate}
enum AnthropicModel {
  /// The Haiku model, optimized for concise and creative responses.
  haiku('claude-haiku-4-6'),

  /// The Sonnet model, designed for more detailed and structured responses.
  sonnet('claude-sonnet-4-6'),

  /// The Opus model, focused on generating high-quality and coherent responses.
  opus('claude-opus-4-7')
  ;

  /// {@macro anthropic_model}
  const AnthropicModel(this.name);

  /// The name of the model as recognized by the Anthropic API.
  final String name;
}

/// {@template anthropic_repository}
/// A package to manage the interaction with Anthropic's Claude API.
/// {@endtemplate}
class AnthropicRepository {
  /// {@macro anthropic_repository}
  const AnthropicRepository({
    required AnthropicClient client,
    this.model = AnthropicModel.sonnet,
    this.maxTokens = 1000,
    this.systemPrompt,
  }) : _client = client;

  final AnthropicClient _client;

  /// The model to use for the chat interactions.
  final AnthropicModel model;

  /// The maximum number of tokens to generate in the response.
  final int maxTokens;

  /// The system prompt to guide the assistant's behavior and responses.
  final String? systemPrompt;

  /// Converts the system prompt string into a [SystemPrompt] for API requests.
  SystemPrompt? get system {
    return systemPrompt != null ? SystemPrompt.text(systemPrompt!) : null;
  }

  /// Adds a user message to the conversation.
  Future<void> addUserMessage({
    required String text,
    required List<String> messages,
    double temperature = 0.0,
  }) async {
    await _client.messages.create(
      MessageCreateRequest(
        model: model.name,
        system: system,
        messages: messages.map(InputMessage.user).toList(),
        maxTokens: maxTokens,
        temperature: temperature,
      ),
    );
  }

  /// Adds an assistant message to the conversation.
  Future<void> addAssistantMessage({
    required String text,
    required List<String> messages,
    double temperature = 0.0,
  }) async {
    await _client.messages.create(
      MessageCreateRequest(
        model: model.name,
        system: system,
        messages: messages.map(InputMessage.assistant).toList(),
        maxTokens: maxTokens,
        temperature: temperature,
      ),
    );
  }

  /// Sends a chat message and receives a response from the assistant.
  Future<String> chat({
    required List<InputMessage> messages,
    double temperature = 0.0,
    List<String>? stopSequences,
  }) async {
    final response = await _client.messages.create(
      MessageCreateRequest(
        model: model.name,
        system: system,
        messages: messages,
        maxTokens: maxTokens,
        temperature: temperature,
        stopSequences: stopSequences,
      ),
    );
    return response.text;
  }

  /// Sends a chat and receives a stream of responses from the assistant.
  Stream<String> chatStream({
    required List<InputMessage> messages,
    double temperature = 0.0,
    List<String>? stopSequences,
  }) async* {
    final events = _client.messages.createStream(
      MessageCreateRequest(
        model: model.name,
        system: system,
        messages: messages,
        maxTokens: maxTokens,
        temperature: temperature,
        stopSequences: stopSequences,
      ),
    );

    await for (final event in events) {
      if (event is! ContentBlockDeltaEvent) continue;
      final delta = event.delta;
      if (delta is TextDelta) yield delta.text;
    }
  }
}
