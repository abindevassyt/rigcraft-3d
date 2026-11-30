import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';

@immutable
class AuthState {
  const AuthState({
    this.token,
    this.userId,
    this.email = 'guest@rigcraft3d.local',
    this.username = 'guest',
    this.role = 'GUEST',
    this.isLoading = false,
    this.error,
    this.guestEntered = false,
  });

  final String? token;
  final String? userId;
  final String email;
  final String username;
  final String role;
  final bool isLoading;
  final String? error;
  final bool guestEntered;

  bool get isAuthenticated => token != null && role != 'GUEST';
  bool get hasEnteredApp => isAuthenticated || guestEntered;

  AuthState copyWith({
    String? token,
    String? userId,
    String? email,
    String? username,
    String? role,
    bool? isLoading,
    String? error,
    bool? guestEntered,
    bool clearToken = false,
  }) {
    return AuthState(
      token: clearToken ? null : (token ?? this.token),
      userId: userId ?? this.userId,
      email: email ?? this.email,
      username: username ?? this.username,
      role: role ?? this.role,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      guestEntered: guestEntered ?? this.guestEntered,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(const AuthState());

  final Ref _ref;

  Future<bool> signUp({
    required String email,
    required String username,
    required String password,
    String role = 'BUILDER',
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final api = _ref.read(apiClientProvider);
      final resp = await api.dio.post<Map<String, dynamic>>(
        '/auth/signup',
        data: {
          'email': email,
          'username': username,
          'password': password,
          'role': role,
        },
      );
      return _applyTokenResponse(resp.data ?? const {});
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final api = _ref.read(apiClientProvider);
      final resp = await api.dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return _applyTokenResponse(resp.data ?? const {});
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
      return false;
    }
  }

  bool _applyTokenResponse(Map<String, dynamic> data) {
    final token = data['access_token'] as String?;
    if (token == null) {
      state = state.copyWith(isLoading: false, error: 'Missing access token');
      return false;
    }
    _ref.read(apiClientProvider).dio.options.headers['Authorization'] =
        'Bearer $token';
    state = state.copyWith(
      token: token,
      userId: data['user_id'] as String?,
      email: data['email'] as String? ?? state.email,
      username: data['username'] as String? ?? state.username,
      role: data['role'] as String? ?? 'BUILDER',
      isLoading: false,
      error: null,
    );
    return true;
  }

  void continueAsGuest() {
    state = state.copyWith(guestEntered: true, error: null);
  }

  void signOut() {
    _ref.read(apiClientProvider).dio.options.headers.remove('Authorization');
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});
