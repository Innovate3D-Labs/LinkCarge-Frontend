import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/charger_model.dart';
import '../../../core/models/review_model.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/error_widget.dart';
import '../../../shared/widgets/custom_button.dart';
import '../providers/charger_detail_provider.dart';

class ChargerDetailScreen extends ConsumerStatefulWidget {
  final String chargerId;

  const ChargerDetailScreen({super.key, required this.chargerId});

  @override
  ConsumerState<ChargerDetailScreen> createState() => _ChargerDetailScreenState();
}

class _ChargerDetailScreenState extends ConsumerState<ChargerDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(chargerDetailProvider.notifier).loadCharger(widget.chargerId);
      ref.read(chargerDetailProvider.notifier).loadReviews(widget.chargerId);
    });
  }

  Future<void> _openMaps(Charger charger) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${charger.latitude},${charger.longitude}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailState = ref.watch(chargerDetailProvider);

    if (detailState.isLoading && detailState.charger == null) {
      return const Scaffold(body: LoadingWidget());
    }

    if (detailState.error != null && detailState.charger == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorDisplayWidget(
          message: detailState.error!,
          onRetry: () {
            ref.read(chargerDetailProvider.notifier).loadCharger(widget.chargerId);
          },
        ),
      );
    }

    final charger = detailState.charger;
    if (charger == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Charger not found')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App bar with image
          _buildAppBar(charger),

          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(charger),
                _buildHostInfo(charger),
                _buildDescription(charger),
                _buildChargerSpecs(charger),
                _buildAmenities(charger),
                _buildLocation(charger),
                _buildReviews(detailState.reviews),
                const SizedBox(height: 100), // Space for bottom bar
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(charger),
    );
  }

  Widget _buildAppBar(Charger charger) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: charger.photos.isNotEmpty
            ? PageView.builder(
                itemCount: charger.photos.length,
                itemBuilder: (context, index) {
                  return CachedNetworkImage(
                    imageUrl: charger.photos[index],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.teslaGray,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.teslaGray,
                      child: const Icon(Icons.ev_station, size: 64),
                    ),
                  );
                },
              )
            : Container(
                color: AppColors.teslaGray,
                child: const Icon(Icons.ev_station, size: 64),
              ),
      ),
    );
  }

  Widget _buildHeader(Charger charger) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  charger.title,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              if (charger.isVerified)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.accentBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: AppColors.teslaWhite,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star, color: AppColors.accentOrange, size: 20),
              const SizedBox(width: 4),
              Text(
                '${charger.rating.toStringAsFixed(1)} (${charger.reviewCount} reviews)',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 20),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  charger.address,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHostInfo(Charger charger) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.teslaGray,
              backgroundImage: charger.hostAvatar != null
                  ? CachedNetworkImageProvider(charger.hostAvatar!)
                  : null,
              child: charger.hostAvatar == null
                  ? Text(
                      charger.hostName[0],
                      style: const TextStyle(
                        color: AppColors.teslaWhite,
                        fontSize: 24,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hosted by ${charger.hostName}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tesla Owner',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.message),
              onPressed: () {
                // TODO: Open chat
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescription(Charger charger) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About this charger',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            charger.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildChargerSpecs(Charger charger) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Charger Specifications',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildSpecRow('Type', charger.chargerTypeDisplay),
            _buildSpecRow('Max Power', '${charger.maxPowerKw} kW'),
            _buildSpecRow('Price', charger.formattedPrice),
            _buildSpecRow(
              'Status',
              charger.isAvailable ? 'Available' : 'Unavailable',
              statusColor: charger.isAvailable ? AppColors.success : AppColors.error,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, String value, {Color? statusColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenities(Charger charger) {
    if (charger.amenities.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Amenities',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: charger.amenities.map((amenity) {
              return Chip(
                label: Text(amenity),
                avatar: const Icon(Icons.check_circle, size: 18),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocation(Charger charger) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Location',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: () => _openMaps(charger),
                  icon: const Icon(Icons.directions),
                  label: const Text('Get Directions'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(charger.latitude, charger.longitude),
                initialZoom: 15,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.linkcarge.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(charger.latitude, charger.longitude),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.ev_station,
                        size: 40,
                        color: AppColors.teslaRed,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviews(List<Review> reviews) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reviews',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          if (reviews.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No reviews yet'),
              ),
            )
          else
            ...reviews.take(3).map((review) => _buildReviewCard(review)),
          if (reviews.length > 3)
            TextButton(
              onPressed: () {
                // Show all reviews
              },
              child: const Text('Show all reviews'),
            ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Review review) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.teslaGray,
                  backgroundImage: review.authorAvatar != null
                      ? CachedNetworkImageProvider(review.authorAvatar!)
                      : null,
                  child: review.authorAvatar == null
                      ? Text(review.authorName[0])
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.authorName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < review.rating ? Icons.star : Icons.star_border,
                            size: 16,
                            color: AppColors.accentOrange,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (review.comment != null) ...[
              const SizedBox(height: 12),
              Text(
                review.comment!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(Charger charger) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    charger.formattedPrice,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.teslaRed,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    'per kWh',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: PrimaryButton(
                text: 'Book Now',
                onPressed: charger.isAvailable
                    ? () {
                        context.push('/booking/${charger.id}');
                      }
                    : null,
                icon: Icons.event_available,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

