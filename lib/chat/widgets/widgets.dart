import 'dart:async';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:flutter/widgets.dart';

export 'chat_input.dart';
export 'chat_mode_toggle.dart';
export 'citations_bubble.dart';
export 'document_picker_button.dart';
export 'fullscreen_image_viewer.dart';
export 'image_picker_button.dart';
export 'message_bubble.dart';
export 'tool_call_bubble.dart';
export 'tool_result_bubble.dart';
export 'tool_step_card.dart';

extension InputMessageX on InputMessage {
  bool get hasToolUseBlocks {
    if (content is! BlocksMessageContent) return false;
    final messageContent = content as BlocksMessageContent;
    return messageContent.blocks.any((b) => b is ToolUseInputBlock);
  }

  bool get isToolResultMessage {
    if (content is! BlocksMessageContent) return false;
    final messageContent = content as BlocksMessageContent;
    final blocks = messageContent.blocks;
    return blocks.isNotEmpty && blocks.every((b) => b is ToolResultInputBlock);
  }
}

extension ScrollControllerX on ScrollController {
  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hasClients) {
        unawaited(
          animateTo(
            position.maxScrollExtent,
            curve: Curves.easeOut,
            duration: const Duration(milliseconds: 300),
          ),
        );
      }
    });
  }
}
