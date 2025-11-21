import 'package:json_annotation/json_annotation.dart';
import 'package:latlong2/latlong.dart';

part 'charger_model.g.dart';

/// Represents a charging station listing
@JsonSerializable()
class Charger {
  final String id;
  final String hostId;
  final String hostName;
  final String? hostAvatar;
  final String address;
  final double latitude;
  final double longitude;
  final String title;
  final String description;
  final double pricePerKwh;
  final List<String> photos;
  final double rating;
  final int reviewCount;
  final ChargerType chargerType;
  final int maxPowerKw;
  final List<String> amenities;
  final bool isAvailable;
  final bool isVerified;
  final List<DateTime> availableDates;
  final DateTime createdAt;
  final DateTime updatedAt;

  Charger({
    required this.id,
    required this.hostId,
    required this.hostName,
    this.hostAvatar,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.title,
    required this.description,
    required this.pricePerKwh,
    required this.photos,
    this.rating = 0.0,
    this.reviewCount = 0,
    required this.chargerType,
    required this.maxPowerKw,
    required this.amenities,
    this.isAvailable = true,
    this.isVerified = false,
    required this.availableDates,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Charger.fromJson(Map<String, dynamic> json) =>
      _$ChargerFromJson(json);
  
  Map<String, dynamic> toJson() => _$ChargerToJson(this);

  /// Get LatLng for map markers
  LatLng get location => LatLng(latitude, longitude);

  /// Calculate distance from a given point (in km)
  double distanceFrom(LatLng point) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Kilometer, location, point);
  }

  /// Get formatted price
  String get formattedPrice => '\$${pricePerKwh.toStringAsFixed(2)}/kWh';

  /// Get charger type display name
  String get chargerTypeDisplay {
    switch (chargerType) {
      case ChargerType.homeWallConnector:
        return 'Tesla Wall Connector';
      case ChargerType.mobileConnector:
        return 'Mobile Connector';
      case ChargerType.universalWallConnector:
        return 'Universal Wall Connector';
      case ChargerType.other:
        return 'Other';
    }
  }

  /// Copy with method for immutability
  Charger copyWith({
    String? id,
    String? hostId,
    String? hostName,
    String? hostAvatar,
    String? address,
    double? latitude,
    double? longitude,
    String? title,
    String? description,
    double? pricePerKwh,
    List<String>? photos,
    double? rating,
    int? reviewCount,
    ChargerType? chargerType,
    int? maxPowerKw,
    List<String>? amenities,
    bool? isAvailable,
    bool? isVerified,
    List<DateTime>? availableDates,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Charger(
      id: id ?? this.id,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      hostAvatar: hostAvatar ?? this.hostAvatar,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      title: title ?? this.title,
      description: description ?? this.description,
      pricePerKwh: pricePerKwh ?? this.pricePerKwh,
      photos: photos ?? this.photos,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      chargerType: chargerType ?? this.chargerType,
      maxPowerKw: maxPowerKw ?? this.maxPowerKw,
      amenities: amenities ?? this.amenities,
      isAvailable: isAvailable ?? this.isAvailable,
      isVerified: isVerified ?? this.isVerified,
      availableDates: availableDates ?? this.availableDates,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum ChargerType {
  @JsonValue('home_wall_connector')
  homeWallConnector,
  @JsonValue('mobile_connector')
  mobileConnector,
  @JsonValue('universal_wall_connector')
  universalWallConnector,
  @JsonValue('other')
  other,
}

