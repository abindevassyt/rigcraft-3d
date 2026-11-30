import '../../../core/network/api_client.dart';
import '../domain/ai_models.dart';

class AiModeRepository {
  AiModeRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<AIGenerateResponse> generateBuilds(
    AIQuestionnaireAnswers answers,
  ) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/ai/generate',
      data: answers.toJson(),
    );
    return AIGenerateResponse.fromJson(response.data ?? const {});
  }
}
