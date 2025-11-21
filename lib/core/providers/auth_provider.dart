import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/api_service_simple.dart';
import '../models/user_model.dart';

/// Auth state
class AuthState {
  final User? user;
  final bool isAuthenticated;
  final bool isLoading;
  final String? error;

  AuthState({
    this.user,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    User? user,
    bool? isAuthenticated,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Auth provider
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  late ApiService _apiService;

  AuthNotifier(this._authService) : super(AuthState()) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    
    final isAuth = await _authService.isAuthenticated();
    if (isAuth) {
      await _loadUser();
    }
    
    state = state.copyWith(isLoading: false);
  }

  /// Login with Tesla
  Future<void> loginWithTesla() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _authService.loginWithTesla();

      if (result.success) {
        await _loadUser();
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result.error,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Load current user
  Future<void> _loadUser() async {
    try {
      final token = await _authService.getAccessToken();
      _apiService = ApiService(createDio(token));
      
      final user = await _apiService.getCurrentUser();
      
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load user: ${e.toString()}',
      );
    }
  }

  /// Logout
  Future<void> logout() async {
    await _authService.logout();
    state = AuthState();
  }

  /// Update user
  Future<void> updateUser(Map<String, dynamic> data) async {
    try {
      final updatedUser = await _apiService.updateUser(data);
      state = state.copyWith(user: updatedUser);
    } catch (e) {
      state = state.copyWith(error: 'Failed to update user: ${e.toString()}');
    }
  }
}

// Provider instances
final authServiceProvider = Provider((ref) => AuthService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});

