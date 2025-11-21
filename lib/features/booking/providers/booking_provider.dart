import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/charger_model.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/services/api_service_simple.dart';
import '../../../core/providers/auth_provider.dart';

/// Booking state
class BookingState {
  final Charger? charger;
  final Booking? booking;
  final bool isLoading;
  final String? error;

  BookingState({
    this.charger,
    this.booking,
    this.isLoading = false,
    this.error,
  });

  BookingState copyWith({
    Charger? charger,
    Booking? booking,
    bool? isLoading,
    String? error,
  }) {
    return BookingState(
      charger: charger ?? this.charger,
      booking: booking ?? this.booking,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Booking provider
class BookingNotifier extends StateNotifier<BookingState> {
  final ApiService _apiService;

  BookingNotifier(this._apiService) : super(BookingState());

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

  /// Create booking
  Future<void> createBooking(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final booking = await _apiService.createBooking(data);
      state = state.copyWith(booking: booking, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create booking: ${e.toString()}',
      );
    }
  }
}

final bookingProvider = StateNotifierProvider<BookingNotifier, BookingState>((ref) {
  final authState = ref.watch(authProvider);
  final token = authState.user != null ? 'token_placeholder' : null;
  
  return BookingNotifier(ApiService(createDio(token)));
});

