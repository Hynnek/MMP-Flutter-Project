import 'package:bungkus_lagi/models/food.dart';
import 'package:equatable/equatable.dart';

abstract class AiEvent extends Equatable {
  const AiEvent();

  @override
  List<Object?> get props => [];
}

final class AskAiQuestion extends AiEvent {
  final String question;
  final List<String> availableFoods;

  const AskAiQuestion({
    required this.question,
    this.availableFoods = const [],
  });

  @override
  List<Object?> get props => [question, availableFoods];
}

final class AskFoodSafetyTips extends AiEvent {
  final Food food;

  const AskFoodSafetyTips({required this.food});

  @override
  List<Object?> get props => [food];
}

final class ClearAiChat extends AiEvent {
  const ClearAiChat();
}
