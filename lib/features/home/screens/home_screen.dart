import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_config.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/error_widget.dart';
import '../../../shared/widgets/charger_card.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../providers/home_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  bool _showList = false;

  @override
  void initState() {
    super.initState();
    // Load chargers when screen initializes
    Future.microtask(() {
      ref.read(homeProvider.notifier).loadChargers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onMarkerTapped(String chargerId) {
    context.push('/charger/$chargerId');
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Map view with OpenStreetMap (FREE!)
          if (homeState.currentLocation != null)
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: homeState.currentLocation!,
                initialZoom: AppConfig.defaultMapZoom,
                onTap: (_, __) => setState(() => _showList = false),
              ),
              children: [
                // OpenStreetMap Tiles (FREE!)
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.linkcarge.app',
                ),
                // Charger Markers
                MarkerLayer(
                  markers: _buildMarkers(homeState),
                ),
              ],
            ),

          // Loading overlay
          if (homeState.isLoading)
            const LoadingOverlay(message: 'Loading chargers...'),

          // Error
          if (homeState.error != null && !homeState.isLoading)
            ErrorDisplayWidget(
              message: homeState.error!,
              onRetry: () {
                ref.read(homeProvider.notifier).loadChargers();
              },
            ),

          // Top UI (Search bar and filters)
          SafeArea(
            child: Column(
              children: [
                _buildSearchBar(),
                const SizedBox(height: 8),
                _buildFilterChips(),
              ],
            ),
          ),

          // Bottom sheet with chargers list
          if (_showList && homeState.filteredChargers.isNotEmpty)
            _buildChargersList(homeState),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Toggle list view
          FloatingActionButton(
            heroTag: 'toggle_list',
            onPressed: () {
              setState(() {
                _showList = !_showList;
              });
            },
            backgroundColor: AppColors.teslaWhite,
            child: Icon(
              _showList ? Icons.map : Icons.list,
              color: AppColors.teslaBlack,
            ),
          ),
          const SizedBox(height: 16),
          // Create listing (host mode)
          FloatingActionButton(
            heroTag: 'create_listing',
            onPressed: () {
              context.push('/create-listing');
            },
            backgroundColor: AppColors.teslaRed,
            child: const Icon(
              Icons.add,
              color: AppColors.teslaWhite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: SearchField(
            hint: AppStrings.searchChargers,
            controller: _searchController,
            onChanged: (value) {
              ref.read(homeProvider.notifier).searchChargers(value);
            },
            onClear: () {
              ref.read(homeProvider.notifier).searchChargers('');
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final homeState = ref.watch(homeProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          FilterChip(
            label: Text(AppStrings.filterByPrice),
            selected: homeState.selectedFilter == FilterType.price,
            onSelected: (selected) {
              ref.read(homeProvider.notifier).setFilter(
                    selected ? FilterType.price : null,
                  );
            },
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(AppStrings.filterByDistance),
            selected: homeState.selectedFilter == FilterType.distance,
            onSelected: (selected) {
              ref.read(homeProvider.notifier).setFilter(
                    selected ? FilterType.distance : null,
                  );
            },
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(AppStrings.filterByRating),
            selected: homeState.selectedFilter == FilterType.rating,
            onSelected: (selected) {
              ref.read(homeProvider.notifier).setFilter(
                    selected ? FilterType.rating : null,
                  );
            },
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text('Available Now'),
            selected: homeState.showOnlyAvailable,
            onSelected: (selected) {
              ref.read(homeProvider.notifier).toggleAvailableOnly();
            },
          ),
        ],
      ),
    );
  }

  List<Marker> _buildMarkers(HomeState state) {
    return state.filteredChargers.map((charger) {
      return Marker(
        point: LatLng(charger.latitude, charger.longitude),
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _onMarkerTapped(charger.id),
          child: Icon(
            Icons.ev_station,
            size: 40,
            color: charger.isAvailable ? AppColors.teslaRed : AppColors.accentOrange,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildChargersList(HomeState state) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.2,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.teslaLightGray.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${state.filteredChargers.length} chargers nearby',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _showList = false;
                        });
                      },
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),

              // List
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: state.filteredChargers.length,
                  itemBuilder: (context, index) {
                    final charger = state.filteredChargers[index];
                    final distance = state.currentLocation != null
                        ? charger.distanceFrom(state.currentLocation!)
                        : null;

                    return ChargerCard(
                      charger: charger,
                      distance: distance,
                      onTap: () => _onMarkerTapped(charger.id),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

