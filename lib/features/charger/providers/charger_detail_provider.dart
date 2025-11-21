import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/charger_model.dart';
import '../../../core/models/review_model.dart';
import '../../../core/services/api_service_simple.dart';
import '../../../core/providers/auth_provider.dart';

/// Charger detail state
class ChargerDetailState {
  final Charger? charger;
  final List<Review> reviews;
  final bool isLoading;
  final String? error;

  ChargerDetailState({
    this.charger,
    this.reviews = const [],
    this.isLoading = false,
    this.error,
  });

  ChargerDetailState copyWith({
    Charger? charger,
    List<Review>? reviews,
    bool? isLoading,
    String? error,
  }) {
    return ChargerDetailState(
      charger: charger ?? this.charger,
      reviews: reviews ?? this.reviews,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Charger detail provider
class ChargerDetailNotifier extends StateNotifier<ChargerDetailState> {
  final ApiService _apiService;

  ChargerDetailNotifier(this._apiService) : super(ChargerDetailState());

  /// Load charger details
  Future<void> loadCharger(String chargerId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final charger = await _apiService.getCharger(chargerId);
      state = state.copyWith(charger: charger, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load charger: ${e.toString()}',
      );
    }
  }

  /// Load reviews
  Future<void> loadReviews(String chargerId) async {
    try {
      final reviews = await _apiService.getChargerReviews(chargerId);
      state = state.copyWith(reviews: reviews);
    } catch (e) {
      // Fail silently for reviews
    }
  }
}

final chargerDetailProvider = StateNotifierProvider<ChargerDetailNotifier, ChargerDetailState>((ref) {
  final authState = ref.watch(authProvider);
  final token = authState.user != null ? 'token_placeholder' : null;
  
  return ChargerDetailNotifier(ApiService(createDio(token)));
});

