import 'package:demiand_ai/core/di/injection.dart';
import 'package:demiand_ai/features/ai_assistant/domain/entities/chat_message.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/cubit/ai_chat_cubit.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/cubit/ai_chat_state.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/widgets/chat_input_field.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/widgets/chat_message_bubble.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/widgets/conversation_drawer.dart';
import 'package:demiand_ai/features/ai_assistant/presentation/widgets/suggested_prompts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// AI Chat page
class AiChatPage extends StatelessWidget {
  /// Creates an AiChatPage
  const AiChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AiChatCubit>()..loadConversations(),
      child: const _AiChatView(),
    );
  }
}

class _AiChatView extends StatefulWidget {
  const _AiChatView();

  @override
  State<_AiChatView> createState() => _AiChatViewState();
}

class _AiChatViewState extends State<_AiChatView> {
  final _scrollController = ScrollController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: BlocBuilder<AiChatCubit, AiChatState>(
          buildWhen: (prev, curr) =>
              prev.currentConversation != curr.currentConversation,
          builder: (context, state) {
            return Text(
              state.currentConversation?.title ?? 'AI Assistant',
            );
          },
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.read<AiChatCubit>().createConversation();
            },
          ),
        ],
      ),
      drawer: const ConversationDrawer(),
      body: BlocConsumer<AiChatCubit, AiChatState>(
        listenWhen: (prev, curr) =>
            prev.messages.length != curr.messages.length ||
            prev.streamingMessage != curr.streamingMessage,
        listener: (context, state) {
          _scrollToBottom();
        },
        builder: (context, state) {
          if (state.status == AiChatStatus.loading &&
              state.currentConversation == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.currentConversation == null) {
            return _EmptyState(
              prompts: state.suggestedPrompts,
              onPromptTap: (prompt) => _startNewConversation(context, prompt),
            );
          }

          return Column(
            children: [
              Expanded(
                child: _ChatMessagesList(
                  scrollController: _scrollController,
                  messages: state.messages,
                  streamingMessage: state.streamingMessage,
                ),
              ),
              if (state.messages.isEmpty && state.suggestedPrompts.isNotEmpty)
                SuggestedPrompts(
                  prompts: state.suggestedPrompts,
                  onPromptTap: (prompt) => _sendMessage(context, prompt),
                ),
              ChatInputField(
                onSend: (message) => _sendMessage(context, message),
                isLoading: state.isSending,
              ),
            ],
          );
        },
      ),
    );
  }

  void _startNewConversation(BuildContext context, String message) {
    context.read<AiChatCubit>().createConversation().then((_) {
      _sendMessage(context, message);
    });
  }

  void _sendMessage(BuildContext context, String message) {
    if (message.trim().isEmpty) return;
    context.read<AiChatCubit>().sendMessage(message);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.prompts,
    required this.onPromptTap,
  });

  final List<String> prompts;
  final ValueChanged<String> onPromptTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assistant,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'AI Kitchen Assistant',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Start a conversation to get help with recipes,\ncooking tips, and more!',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            if (prompts.isNotEmpty) ...[
              Text(
                'Try asking:',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: prompts
                    .map((prompt) => ActionChip(
                          label: Text(prompt),
                          onPressed: () => onPromptTap(prompt),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChatMessagesList extends StatelessWidget {
  const _ChatMessagesList({
    required this.scrollController,
    required this.messages,
    this.streamingMessage,
  });

  final ScrollController scrollController;
  final List<ChatMessage> messages;
  final ChatMessage? streamingMessage;

  @override
  Widget build(BuildContext context) {
    final itemCount = messages.length + (streamingMessage != null ? 1 : 0);

    if (itemCount == 0) {
      return const SizedBox.shrink();
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index == messages.length && streamingMessage != null) {
          return ChatMessageBubble(message: streamingMessage!);
        }
        return ChatMessageBubble(message: messages[index]);
      },
    );
  }
}
