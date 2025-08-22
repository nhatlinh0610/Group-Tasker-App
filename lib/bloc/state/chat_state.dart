import '../../index.dart';

abstract class ChatState extends Equatable {
  const ChatState();
  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatSending extends ChatState {}

class ChatLoading extends ChatState {
  final String message;

  const ChatLoading({this.message = 'Đang tải...'});

  ChatLoading copyWith({String? message}) {
    return ChatLoading(message: message ?? this.message);
  }

  @override
  List<Object?> get props => [message];
}

class ChatLoaded extends ChatState {
  final List<Messages> messages;
  const ChatLoaded(this.messages);

  @override
  List<Object?> get props => [messages];
}

class ChatSendSuccess extends ChatState {
  final Messages message;
  const ChatSendSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class ChatError extends ChatState {
  final String message;
  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}
