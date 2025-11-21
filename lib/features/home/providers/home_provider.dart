import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/models/charger_model.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/api_service_simple.dart';
import '../../../core/providers/auth_provider.dart';

enum FilterType { price, distance, rating }

/// Home screen state
class HomeState {
  final List<Charger> chargers;
  final List<Charger> filteredChargers;
  final LatLng? currentLocation;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final FilterType? selectedFilter;
  final bool showOnlyAvailable;

  HomeState({
    this.chargers = const [],
    this.filteredChargers = const [],
    this.currentLocation,
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.selectedFilter,
    this.showOnlyAvailable = false,
  });

  HomeState copyWith({
    List<Charger>? chargers,
    List<Charger>? filteredChargers,
    LatLng? currentLocation,
    bool? isLoading,
    String? error,
    String? searchQuery,
    FilterType? selectedFilter,
    bool? showOnlyAvailable,
  }) {
    return HomeState(
      chargers: chargers ?? this.chargers,
      filteredChargers: filteredChargers ?? this.filteredChargers,
      currentLocation: currentLocation ?? this.currentLocation,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      showOnlyAvailable: showOnlyAvailable ?? this.showOnlyAvailable,
    );
  }
}

/// Home screen provider
class HomeNotifier extends StateNotifier<HomeState> {
  final LocationService _locationService;
  final ApiService _apiService;

  HomeNotifier(this._locationService, this._apiService) : super(HomeState()) {
    _init();
  }

  Future<void> _init() async {
    await _loadCurrentLocation();
  }

  /// Load current location
  Future<void> _loadCurrentLocation() async {
    try {
      final location = await _locationService.getCurrentLocation();
      state = state.copyWith(currentLocation: location);
    } catch (e) {
      state = state.copyWith(error: 'Failed to get location: ${e.toString()}');
    }
  }

  /// Load chargers
  Future<void> loadChargers() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final chargers = await _apiService.getChargers(
        latitude: state.currentLocation?.latitude,
        longitude: state.currentLocation?.longitude,
        radiusKm: 50,
      );

      state = state.copyWith(
        chargers: chargers,
        filteredChargers: chargers,
        isLoading: false,
      );

      _applyFilters();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load chargers: ${e.toString()}',
      );
    }
  }

  /// Search chargers
  void searchChargers(String query) {
    state = state.copyWith(searchQuery: query);
    _applyFilters();
  }

  /// Set filter
  void setFilter(FilterType? filter) {
    state = state.copyWith(selectedFilter: filter);
    _applyFilters();
  }

  /// Toggle available only
  void toggleAvailableOnly() {
    state = state.copyWith(showOnlyAvailable: !state.showOnlyAvailable);
    _applyFilters();
  }

  /// Apply filters
  void _applyFilters() {
    var filtered = List<Charger>.from(state.chargers);

    // Search filter
    if (state.searchQuery.isNotEmpty) {
      filtered = filtered.where((charger) {
        final query = state.searchQuery.toLowerCase();
        return charger.title.toLowerCase().contains(query) ||
            charger.address.toLowerCase().contains(query) ||
            charger.hostName.toLowerCase().contains(query);
      }).toList();
    }

    // Available only filter
    if (state.showOnlyAvailable) {
      filtered = filtered.where((charger) => charger.isAvailable).toList();
    }

    // Sort by selected filter
    if (state.selectedFilter != null && state.currentLocation != null) {
      switch (state.selectedFilter!) {
        case FilterType.price:
          filtered.sort((a, b) => a.pricePerKwh.compareTo(b.pricePerKwh));
          break;
        case FilterType.distance:
          filtered.sort((a, b) {
            final distA = a.distanceFrom(state.currentLocation!);
            final distB = b.distanceFrom(state.currentLocation!);
            return distA.compareTo(distB);
          });
          break;
        case FilterType.rating:
          filtered.sort((a, b) => b.rating.compareTo(a.rating));
          break;
      }
    }

    state = state.copyWith(filteredChargers: filtered);
  }
}

// Provider instances
final locationServiceProvider = Provider((ref) => LocationService());

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final authState = ref.watch(authProvider);
  final token = authState.user != null ? 'token_placeholder' : null;
  
  return HomeNotifier(
    ref.watch(locationServiceProvider),
    ApiService(createDio(token)),
  );
});

