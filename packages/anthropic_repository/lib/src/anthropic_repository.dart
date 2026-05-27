import 'dart:typed_data';

import 'package:anthropic_repository/src/models/models.dart';
import 'package:anthropic_repository/src/tools/tools.dart';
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
    this.thinkingBudget = 1024,
    this.systemPrompt,
  }) : _client = client;

  final AnthropicClient _client;

  /// The model to use for the chat interactions.
  final AnthropicModel model;

  /// The maximum number of tokens to generate in the response.
  final int maxTokens;

  /// The token budget allocated for the model's "thinking" process.
  final int thinkingBudget;

  /// The system prompt to guide the assistant's behavior and responses.
  final String? systemPrompt;

  /// Converts the system prompt string into a [SystemPrompt] for API requests.
  ///
  /// Wraps the text in a [SystemTextBlock] marked with [CacheControlEphemeral]
  /// so the system prompt is eligible for prompt caching on every request.
  SystemPrompt? get system {
    if (systemPrompt == null) return null;
    return SystemPrompt.blocks([
      SystemTextBlock(
        text: systemPrompt!,
        cacheControl: const CacheControlEphemeral(),
      ),
    ]);
  }

  /// A list of tool definitions that can be used in the chat interactions.
  ///
  /// The last tool in the list is marked with [CacheControlEphemeral] so that
  /// the entire tools block is eligible for prompt caching on every request.
  List<ToolDefinition> get tools => [
    ToolDefinition.custom(setReminderTool),
    ToolDefinition.custom(saveArticleTool),
    ToolDefinition.custom(shortArticleTool),
    ToolDefinition.custom(getCurrentDatetimeTool),
    ToolDefinition.custom(
      addDurationToDatetimeTool.copyWith(
        cacheControl: const CacheControlEphemeral(),
      ),
    ),
  ];

  /// Adds a user message to the conversation.
  Future<void> addUserMessage({
    required String text,
    required List<String> messages,
    double temperature = 0.0,
  }) async {
    await _client.messages.create(
      MessageCreateRequest(
        model: model.name,
        tools: tools,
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
        tools: tools,
        system: system,
        messages: messages.map(InputMessage.assistant).toList(),
        maxTokens: maxTokens,
        temperature: temperature,
      ),
    );
  }

  /// Uploads a file to the Files API from raw bytes.
  Future<FileMetadata> uploadFile({
    required List<int> bytes,
    required String fileName,
    String? mimeType,
  }) {
    return _client.files.uploadBytes(
      bytes: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  /// Downloads the content of a previously uploaded file by its [fileId].
  Future<Uint8List> downloadFile(String fileId) {
    return _client.files.download(fileId: fileId);
  }

  /// Deletes a file from the Files API by its [fileId].
  Future<FileDeleteResponse> deleteFile(String fileId) {
    return _client.files.deleteFile(fileId: fileId);
  }

  /// Retrieves metadata for a previously uploaded file by its [fileId].
  Future<FileMetadata> retrieveFile(String fileId) {
    return _client.files.retrieve(fileId: fileId);
  }

  /// Sends a chat message and receives a response from the assistant.
  ///
  /// Runs an agentic loop: whenever the model responds with
  /// [StopReason.toolUse] all requested tools are executed and their results
  /// are fed back as a user message.
  Future<ChatResult> chat({
    required List<InputMessage> messages,
    double temperature = 0.0,
    List<String>? stopSequences,
    bool thinking = false,
    List<ToolDefinition>? extraTools,
    int? maxTokens,
  }) async {
    var currentMessages = messages;
    final citations = <Citation>[];
    final fileOutputIds = <String>[];
    final allTools = [...tools, ...?extraTools];
    final betas = _betasFor(messages);

    while (true) {
      final response = await _client.messages.create(
        MessageCreateRequest(
          model: model.name,
          tools: allTools,
          system: system,
          messages: currentMessages,
          maxTokens: maxTokens ?? this.maxTokens,
          temperature: temperature,
          stopSequences: stopSequences,
          thinking: thinking
              ? ThinkingConfig.enabled(budgetTokens: thinkingBudget)
              : ThinkingConfig.disabled(),
        ),
        betas: betas,
      );

      for (final block in response.content) {
        if (block is TextBlock) citations.addAll(block.citations ?? const []);
        if (block is BashCodeExecutionToolResultBlock) {
          final content = block.content;
          if (content['type'] == 'bash_code_execution_result') {
            final outputs = content['content'] as List<dynamic>? ?? [];
            for (final output in outputs) {
              final fileId =
                  (output as Map<String, dynamic>)['file_id'] as String?;
              if (fileId != null) fileOutputIds.add(fileId);
            }
          }
        }
      }

      final assistantBlocks = response.content.map(
        (block) => switch (block) {
          TextBlock(:final text) => TextInputBlock(text),
          ToolUseBlock(:final id, :final name, :final input) =>
            ToolUseInputBlock(id: id, name: name, input: input),
          ServerToolUseBlock(:final id, :final name, :final input) =>
            ServerToolUseInputBlock(id: id, name: name, input: input),
          ContainerUploadBlock(:final fileId) => ContainerUploadInputBlock(
            fileId: fileId,
          ),
          CodeExecutionToolResultBlock(:final toolUseId, :final content) =>
            CodeExecutionToolResultInputBlock(
              toolUseId: toolUseId,
              content: content,
            ),
          BashCodeExecutionToolResultBlock(:final toolUseId, :final content) =>
            BashCodeExecutionToolResultInputBlock(
              toolUseId: toolUseId,
              content: content,
            ),
          TextEditorCodeExecutionToolResultBlock(
            :final toolUseId,
            :final content,
          ) =>
            TextEditorCodeExecutionToolResultInputBlock(
              toolUseId: toolUseId,
              content: content,
            ),
          _ => TextInputBlock(block.toJson().toString()),
        },
      );

      currentMessages = [
        ...currentMessages,
        InputMessage.assistantBlocks([...assistantBlocks]),
      ];

      if (response.stopReason != StopReason.toolUse) {
        return ChatResult(
          messages: currentMessages,
          citations: citations,
          fileOutputIds: fileOutputIds,
        );
      }

      final toolResults = runTools(response.content);

      currentMessages = [
        ...currentMessages,
        InputMessage.userBlocks(toolResults),
      ];
    }
  }

  /// Sends a chat and receives a stream of [ChatStreamEvent]s.
  ///
  /// Runs the same agentic loop as [chat]: whenever the model responds with
  /// [StopReason.toolUse] all requested tools are executed and their results
  /// are fed back as a user message.
  ///
  /// Pass [extraTools] to include additional tools such as code execution
  /// (see [chat] for an example).
  ///
  /// This repeats until the model stops for any other reason,
  /// at which point the stream closes.
  Stream<ChatStreamEvent> chatStream({
    required List<InputMessage> messages,
    bool thinking = false,
    ToolChoice? toolChoice,
    double temperature = 0.0,
    List<String>? stopSequences,
    List<ToolDefinition>? extraTools,
    int? maxTokens,
  }) async* {
    var currentMessages = messages;
    final allTools = [...tools, ...?extraTools];
    final betas = _betasFor(messages);

    while (true) {
      final accumulator = MessageStreamAccumulator();

      final events = _client.messages.createStream(
        MessageCreateRequest(
          model: model.name,
          tools: allTools,
          system: system,
          messages: currentMessages,
          maxTokens: maxTokens ?? this.maxTokens,
          toolChoice: toolChoice,
          temperature: temperature,
          stopSequences: stopSequences,
          thinking: thinking
              ? ThinkingConfig.enabled(budgetTokens: thinkingBudget)
              : ThinkingConfig.disabled(),
        ),
        betas: betas,
      );

      await for (final event in events) {
        accumulator.add(event);

        if (event is ContentBlockDeltaEvent) {
          final delta = event.delta;
          if (delta is TextDelta) {
            yield ChatStreamEvent.text(delta.text);
          }

          if (delta is InputJsonDelta && delta.partialJson.isNotEmpty) {
            yield ChatStreamEvent.inputJson(delta.partialJson);
          }

          if (delta is CitationsDelta) {
            yield ChatStreamEvent.citation(delta.citation);
          }
        }

        if (event is ContentBlockStartEvent) {
          final block = event.contentBlock;
          if (block is ToolUseBlock) {
            yield ChatStreamEvent.toolCallStart(block.name);
          } else if (block is ServerToolUseBlock) {
            yield ChatStreamEvent.toolCallStart(block.name);
          }
        }

        if (event is ContentBlockStopEvent) {
          yield const ChatStreamEvent.blockStop();
        }
      }

      final response = accumulator.toMessage();

      for (final block in response.content) {
        if (block is BashCodeExecutionToolResultBlock) {
          final content = block.content;
          if (content['type'] == 'bash_code_execution_result') {
            final outputs = content['content'] as List<dynamic>? ?? [];
            for (final output in outputs) {
              final fileId =
                  (output as Map<String, dynamic>)['file_id'] as String?;
              if (fileId != null) yield ChatStreamEvent.fileOutput(fileId);
            }
          }
        }
      }

      final assistantBlocks = response.content.map(
        (block) => switch (block) {
          TextBlock(:final text) => TextInputBlock(text),
          ToolUseBlock(:final id, :final name, :final input) =>
            ToolUseInputBlock(id: id, name: name, input: input),
          ServerToolUseBlock(:final id, :final name, :final input) =>
            ServerToolUseInputBlock(id: id, name: name, input: input),
          ContainerUploadBlock(:final fileId) => ContainerUploadInputBlock(
            fileId: fileId,
          ),
          CodeExecutionToolResultBlock(:final toolUseId, :final content) =>
            CodeExecutionToolResultInputBlock(
              toolUseId: toolUseId,
              content: content,
            ),
          BashCodeExecutionToolResultBlock(:final toolUseId, :final content) =>
            BashCodeExecutionToolResultInputBlock(
              toolUseId: toolUseId,
              content: content,
            ),
          TextEditorCodeExecutionToolResultBlock(
            :final toolUseId,
            :final content,
          ) =>
            TextEditorCodeExecutionToolResultInputBlock(
              toolUseId: toolUseId,
              content: content,
            ),
          _ => TextInputBlock(block.toJson().toString()),
        },
      );

      currentMessages = [
        ...currentMessages,
        InputMessage.assistantBlocks([...assistantBlocks]),
      ];

      if (response.stopReason != StopReason.toolUse) {
        yield ChatStreamEvent.complete(currentMessages.last);
        return;
      }

      final toolResults = runTools(response.content);

      currentMessages = [
        ...currentMessages,
        InputMessage.userBlocks(toolResults),
      ];

      if (toolChoice != null) return;
    }
  }

  /// Returns `['files-api-2025-04-14']` when any message carries a
  /// [ContainerUploadInputBlock], so the Messages API accepts those blocks.
  List<String> _betasFor(List<InputMessage> messages) {
    final hasContainerUpload = messages.any(
      (m) => m.blocks.any((b) => b is ContainerUploadInputBlock),
    );
    return hasContainerUpload ? ['files-api-2025-04-14'] : const [];
  }

  /// Executes any tool requests found in the provided content blocks
  /// and returns the results as input content blocks.
  List<ToolResultInputBlock> runTools(List<ContentBlock> contents) {
    final toolRequests = contents.whereType<ToolUseBlock>();
    final toolResultBlocks = List<ToolResultInputBlock>.empty(growable: true);

    for (final toolRequest in toolRequests) {
      final rawInput = toolRequest.input as Map<String, dynamic>? ?? {};
      final tool = ToolCall.tryFromName(toolRequest.name);
      if (tool == null) continue;

      final toolOutput = switch (tool) {
        ToolCall.getCurrentDatetime => getCurrentDatetime(
          GetCurrentDatetimeInput.fromJson(rawInput),
        ),
        ToolCall.addDurationToDatetime => addDurationToDatetime(
          AddDurationToDatetimeInput.fromJson(rawInput),
        ),
        ToolCall.setReminder => setReminder(
          SetReminderInput.fromJson(rawInput),
        ),
        ToolCall.saveArticle => saveArticle(
          SaveArticleInput.fromJson(rawInput),
        ),
        ToolCall.shortArticle => shortArticle(
          SaveArticleInput.fromJson(rawInput),
        ),
      };

      final toolResultBlock = ToolResultInputBlock(
        toolUseId: toolRequest.id,
        content: [ToolResultTextContent(toolOutput)],
        isError: false,
      );

      toolResultBlocks.add(toolResultBlock);
    }

    return toolResultBlocks;
  }
}
