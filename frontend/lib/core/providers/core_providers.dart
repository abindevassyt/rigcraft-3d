import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import '../theme/app_theme.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final themeModeProvider = StateProvider<AppThemeMode>((ref) {
  return AppThemeMode.dark;
});

final backendHealthProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final client = ref.watch(apiClientProvider);
  final response = await client.getHealth();
  return Map<String, dynamic>.from(response.data as Map);
});
