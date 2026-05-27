part of 'normal_chat_bloc.dart';

enum NormalChatStatus { idle, loading, failure }

class NormalChatState {
  const NormalChatState({
    this.status = NormalChatStatus.idle,
    this.citations = const [],
    this.fileImages = const [],
    this.assistantMessage,
  });

  final NormalChatStatus status;
  final List<Citation> citations;
  final List<Uint8List> fileImages;
  final InputMessage? assistantMessage;

  NormalChatState copyWith({
    NormalChatStatus? status,
    List<Citation>? citations,
    List<Uint8List>? fileImages,
    InputMessage? assistantMessage,
  }) {
    return NormalChatState(
      status: status ?? this.status,
      citations: citations ?? this.citations,
      fileImages: fileImages ?? this.fileImages,
      assistantMessage: assistantMessage ?? this.assistantMessage,
    );
  }
}
