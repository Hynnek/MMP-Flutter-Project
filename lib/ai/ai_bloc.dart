import 'package:bloc/bloc.dart';
import 'package:bungkus_lagi/ai/ai_event.dart';
import 'package:bungkus_lagi/ai/ai_state.dart';
import 'package:bungkus_lagi/services/gemini_service.dart';

class AiBloc extends Bloc<AiEvent, AiState> {
  AiBloc({required this._geminiService}) : super(const AiState()) {
    on<AskAiQuestion>(_onAskAiQuestion);
    on<AskFoodSafetyTips>(_onAskFoodSafetyTips);
    on<ClearAiChat>(_onClearAiChat);
  }

  final GeminiService _geminiService;

  Future<void> _onAskAiQuestion(
    AskAiQuestion event,
    Emitter<AiState> emit,
  ) async {
    final trimmed = event.question.trim();
    if (trimmed.isEmpty) return;

    final withUser = [
      ...state.messages,
      AiMessage(text: trimmed, isUser: true, timestamp: DateTime.now()),
    ];
    emit(state.copyWith(messages: withUser, isLoading: true));

    try {
      final reply = await _geminiService.askFoodAssistant(
        trimmed,
        availableFoods: event.availableFoods,
      );
      emit(
        state.copyWith(
          messages: [
            ...withUser,
            AiMessage(text: reply, isUser: false, timestamp: DateTime.now()),
          ],
          isLoading: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          messages: [
            ...withUser,
            AiMessage(
              text: error.toString().replaceFirst('Exception: ', ''),
              isUser: false,
              isError: true,
              timestamp: DateTime.now(),
            ),
          ],
          isLoading: false,
        ),
      );
    }
  }

  Future<void> _onAskFoodSafetyTips(
    AskFoodSafetyTips event,
    Emitter<AiState> emit,
  ) async {
    final userPrompt =
        'Minta tips penyimpanan & keamanan pangan untuk "${event.food.title}" (${event.food.sellerName}).';
    final withUser = [
      ...state.messages,
      AiMessage(text: userPrompt, isUser: true, timestamp: DateTime.now()),
    ];
    emit(state.copyWith(messages: withUser, isLoading: true));

    try {
      final reply = await _geminiService.getStorageAndSafetyTips(event.food);
      emit(
        state.copyWith(
          messages: [
            ...withUser,
            AiMessage(text: reply, isUser: false, timestamp: DateTime.now()),
          ],
          isLoading: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          messages: [
            ...withUser,
            AiMessage(
              text: error.toString().replaceFirst('Exception: ', ''),
              isUser: false,
              isError: true,
              timestamp: DateTime.now(),
            ),
          ],
          isLoading: false,
        ),
      );
    }
  }

  void _onClearAiChat(ClearAiChat event, Emitter<AiState> emit) {
    emit(const AiState());
  }
}
