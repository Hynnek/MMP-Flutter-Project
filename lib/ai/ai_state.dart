import 'package:equatable/equatable.dart';

class AiMessage extends Equatable {
  final String text;
  final bool isUser;
  final bool isError;
  final DateTime timestamp;

  const AiMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [text, isUser, isError, timestamp];
}

class AiState extends Equatable {
  final List<AiMessage> messages;
  final bool isLoading;

  const AiState({
    this.messages = const [],
    this.isLoading = false,
  });

  AiState copyWith({
    List<AiMessage>? messages,
    bool? isLoading,
  }) {
    return AiState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [messages, isLoading];
}
