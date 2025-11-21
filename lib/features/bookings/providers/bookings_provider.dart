import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/services/api_service_simple.dart';
import '../../../core/providers/auth_provider.dart';

/// Bookings state
class BookingsState {
  final List<Booking> guestBookings;
  final List<Booking> hostBookings;
  final bool isLoading;
  final String? error;

  BookingsState({
    this.guestBookings = const [],
    this.hostBookings = const [],
    this.isLoading = false,
    this.error,
  });

  BookingsState copyWith({
    List<Booking>? guestBookings,
    List<Booking>? hostBookings,
    bool? isLoading,
    String? error,
  }) {
    return BookingsState(
      guestBookings: guestBookings ?? this.guestBookings,
      hostBookings: hostBookings ?? this.hostBookings,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Bookings provider
class BookingsNotifier extends StateNotifier<BookingsState> {
  final ApiService _apiService;

  BookingsNotifier(this._apiService) : super(BookingsState());

  /// Load all bookings
  Future<void> loadBookings() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final guestBookings = await _apiService.getBookings(type: 'guest');
      final hostBookings = await _apiService.getBookings(type: 'host');

      state = state.copyWith(
        guestBookings: guestBookings,
        hostBookings: hostBookings,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load bookings: ${e.toString()}',
      );
    }
  }

  /// Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    try {
      await _apiService.cancelBooking(
        bookingId,
        {'reason': 'User cancelled'},
      );
      await loadBookings();
    } catch (e) {
      state = state.copyWith(error: 'Failed to cancel booking: ${e.toString()}');
    }
  }

  /// Start charging session
  Future<void> startSession(String bookingId) async {
    try {
      await _apiService.startSession(bookingId);
      await loadBookings();
    } catch (e) {
      state = state.copyWith(error: 'Failed to start session: ${e.toString()}');
    }
  }

  /// End charging session
  Future<void> endSession(String bookingId) async {
    try {
      await _apiService.endSession(bookingId);
      await loadBookings();
    } catch (e) {
      state = state.copyWith(error: 'Failed to end session: ${e.toString()}');
    }
  }
}

final bookingsProvider = StateNotifierProvider<BookingsNotifier, BookingsState>((ref) {
  final authState = ref.watch(authProvider);
  final token = authState.user != null ? 'token_placeholder' : null;
  
  return BookingsNotifier(ApiService(createDio(token)));
});

