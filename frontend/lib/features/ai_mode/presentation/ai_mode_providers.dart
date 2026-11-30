import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../data/ai_mode_repository.dart';
import '../domain/ai_models.dart';

const _kAiAnswersStorageKey = 'rigcraft_ai_answers_v1';

class AiWizardState {
  const AiWizardState({
    this.currentPillar = 0,
    this.answers = const AIQuestionnaireAnswers(),
    this.isGenerating = false,
    this.errorMessage,
    this.result,
  });

  final int currentPillar;
  final AIQuestionnaireAnswers answers;
  final bool isGenerating;
  final String? errorMessage;
  final AIGenerateResponse? result;

  AiWizardState copyWith({
    int? currentPillar,
    AIQuestionnaireAnswers? answers,
    bool? isGenerating,
    String? errorMessage,
    AIGenerateResponse? result,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return AiWizardState(
      currentPillar: currentPillar ?? this.currentPillar,
      answers: answers ?? this.answers,
      isGenerating: isGenerating ?? this.isGenerating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      result: clearResult ? null : (result ?? this.result),
    );
  }
}

final aiModeRepositoryProvider = Provider<AiModeRepository>((ref) {
  return AiModeRepository(ref.watch(apiClientProvider));
});

class AiWizardNotifier extends StateNotifier<AiWizardState> {
  AiWizardNotifier(this._repository) : super(const AiWizardState()) {
    _restoreSavedAnswers();
  }

  final AiModeRepository _repository;

  Future<void> _restoreSavedAnswers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kAiAnswersStorageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        state = state.copyWith(
          answers: AIQuestionnaireAnswers.fromJson(decoded),
        );
      }
    } catch (_) {
      // Ignore corrupt local draft state
    }
  }

  Future<void> _persistAnswers(AIQuestionnaireAnswers answers) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kAiAnswersStorageKey, jsonEncode(answers.toJson()));
    } catch (_) {
      // Best-effort local persistence
    }
  }

  void setPillar(int index) {
    state = state.copyWith(currentPillar: index.clamp(0, 4));
  }

  void updateAnswers(AIQuestionnaireAnswers updated) {
    state = state.copyWith(answers: updated, clearError: true);
    _persistAnswers(updated);
  }

  void resetWizard() {
    state = const AiWizardState();
    _persistAnswers(const AIQuestionnaireAnswers());
  }

  Future<void> submit() async {
    state = state.copyWith(isGenerating: true, clearError: true);
    try {
      final res = await _repository.generateBuilds(state.answers);
      state = state.copyWith(isGenerating: false, result: res);
    } catch (err) {
      state = state.copyWith(
        isGenerating: false,
        errorMessage: 'Failed to generate AI builds: $err',
      );
    }
  }
}

final aiWizardProvider =
    StateNotifierProvider<AiWizardNotifier, AiWizardState>((ref) {
  return AiWizardNotifier(ref.watch(aiModeRepositoryProvider));
});
