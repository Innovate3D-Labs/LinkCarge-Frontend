import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/models/charger_model.dart';
import '../../../core/services/api_service_simple.dart';
import '../../../core/providers/auth_provider.dart';

/// Listing state
class ListingState {
  final bool isLoading;
  final String? error;
  final Charger? createdCharger;

  ListingState({
    this.isLoading = false,
    this.error,
    this.createdCharger,
  });

  ListingState copyWith({
    bool? isLoading,
    String? error,
    Charger? createdCharger,
  }) {
    return ListingState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      createdCharger: createdCharger ?? this.createdCharger,
    );
  }
}

/// Listing provider
class ListingNotifier extends StateNotifier<ListingState> {
  final ApiService _apiService;

  ListingNotifier(this._apiService) : super(ListingState());

  /// Create new listing
  Future<void> createListing(
    Map<String, dynamic> data,
    List<XFile> images,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Create charger
      final charger = await _apiService.createCharger(data);

      // Upload photos
      for (final image in images) {
        // Note: In real implementation, convert XFile to File
        // await _apiService.uploadChargerPhoto(charger.id, File(image.path));
      }

      state = state.copyWith(
        isLoading: false,
        createdCharger: charger,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create listing: ${e.toString()}',
      );
    }
  }
}

final listingProvider = StateNotifierProvider<ListingNotifier, ListingState>((ref) {
  final authState = ref.watch(authProvider);
  final token = authState.user != null ? 'token_placeholder' : null;
  
  return ListingNotifier(ApiService(createDio(token)));
});

