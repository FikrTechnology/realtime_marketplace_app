import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/usecases.dart';
import 'chat_event.dart';
import 'chat_state.dart';

/// ChatBloc handles all chat-related state management
/// 
/// Key features:
/// - WebSocket connection management
/// - Real-time message streaming
/// - Message sending and receiving
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ConnectChatUseCase connectChatUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final GetMessagesStreamUseCase getMessagesStreamUseCase;
  final DisconnectChatUseCase disconnectChatUseCase;

  final _uuid = const Uuid();
  StreamSubscription? _messageSubscription;

  ChatBloc({
    required this.connectChatUseCase,
    required this.sendMessageUseCase,
    required this.getMessagesStreamUseCase,
    required this.disconnectChatUseCase,
  }) : super(const ChatState()) {
    on<ConnectChat>(_onConnectChat);
    on<DisconnectChat>(_onDisconnectChat);
    on<SendMessage>(_onSendMessage);
    on<MessageReceived>(_onMessageReceived);
    on<ConnectionStatusChanged>(_onConnectionStatusChanged);
  }

  /// Handle chat connection
  Future<void> _onConnectChat(
    ConnectChat event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(connectionStatus: ChatConnectionStatus.connecting));

    final result = await connectChatUseCase(const NoParams());

    result.fold(
      (failure) {
        emit(state.copyWith(
          connectionStatus: ChatConnectionStatus.error,
          errorMessage: failure.message,
        ));
      },
      (_) {
        emit(state.copyWith(connectionStatus: ChatConnectionStatus.connected));
        
        // Subscribe to incoming messages stream
        _subscribeToMessages();
      },
    );
  }

  /// Subscribe to the messages stream
  void _subscribeToMessages() {
    _messageSubscription?.cancel();
    _messageSubscription = getMessagesStreamUseCase().listen(
      (message) {
        add(MessageReceived(message));
      },
    );
  }

  /// Handle chat disconnection
  Future<void> _onDisconnectChat(
    DisconnectChat event,
    Emitter<ChatState> emit,
  ) async {
    _messageSubscription?.cancel();
    await disconnectChatUseCase(const NoParams());
    emit(state.copyWith(connectionStatus: ChatConnectionStatus.disconnected));
  }

  /// Handle sending a message
  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    if (event.content.trim().isEmpty) return;
    if (!state.isConnected) return;

    emit(state.copyWith(isSending: true));

    // Create the message
    final message = ChatMessage(
      id: _uuid.v4(),
      content: event.content.trim(),
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );

    // Add to local messages immediately (optimistic update)
    emit(state.copyWith(
      messages: [...state.messages, message],
      isSending: false,
    ));

    // Send through socket
    final result = await sendMessageUseCase(message);

    result.fold(
      (failure) {
        // Handle send failure - could remove message or mark as failed
        emit(state.copyWith(errorMessage: failure.message));
      },
      (_) {
        // Message sent successfully
      },
    );
  }

  /// Handle incoming message from stream
  void _onMessageReceived(
    MessageReceived event,
    Emitter<ChatState> emit,
  ) {
    // Add message to list
    emit(state.copyWith(
      messages: [...state.messages, event.message],
    ));
  }

  /// Handle connection status change
  void _onConnectionStatusChanged(
    ConnectionStatusChanged event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(
      connectionStatus: event.isConnected
          ? ChatConnectionStatus.connected
          : ChatConnectionStatus.disconnected,
    ));
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    return super.close();
  }
}
