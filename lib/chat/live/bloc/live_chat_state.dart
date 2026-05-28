part of 'live_chat_bloc.dart';

enum LiveChatStatus { idle, loading, failure }

class LiveChatState {
  const LiveChatState({
    this.status = LiveChatStatus.idle,
    this.liveText = '',
    this.liveToolCalls = const [],
    this.citations = const [],
    this.assistantMessages = const [],
    this.fileImages = const [],
  });

  final LiveChatStatus status;
  final String liveText;
  final List<String> liveToolCalls;
  final List<Citation> citations;
  final List<InputMessage> assistantMessages;
  final List<Uint8List> fileImages;

  LiveChatState copyWith({
    LiveChatStatus? status,
    String? liveText,
    List<String>? liveToolCalls,
    List<Citation>? citations,
    List<InputMessage>? assistantMessages,
    List<Uint8List>? fileImages,
  }) {
    return LiveChatState(
      status: status ?? this.status,
      liveText: liveText ?? this.liveText,
      liveToolCalls: liveToolCalls ?? this.liveToolCalls,
      citations: citations ?? this.citations,
      assistantMessages: assistantMessages ?? this.assistantMessages,
      fileImages: fileImages ?? this.fileImages,
    );
  }
}
