import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// Represents a LinkCarge user
@JsonSerializable()
class User {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? avatar;
  final String? phone;
  final bool isVerified;
  final bool isHost;
  final UserVerification? verification;
  final TeslaVehicle? vehicle;
  final UserStats stats;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.avatar,
    this.phone,
    this.isVerified = false,
    this.isHost = false,
    this.verification,
    this.vehicle,
    required this.stats,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserToJson(this);

  /// Get full name
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return firstName ?? lastName ?? 'User';
  }

  /// Get initials for avatar
  String get initials {
    String f = firstName?.isNotEmpty == true ? firstName![0] : '';
    String l = lastName?.isNotEmpty == true ? lastName![0] : '';
    return f + l;
  }

  /// Copy with method
  User copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? avatar,
    String? phone,
    bool? isVerified,
    bool? isHost,
    UserVerification? verification,
    TeslaVehicle? vehicle,
    UserStats? stats,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatar: avatar ?? this.avatar,
      phone: phone ?? this.phone,
      isVerified: isVerified ?? this.isVerified,
      isHost: isHost ?? this.isHost,
      verification: verification ?? this.verification,
      vehicle: vehicle ?? this.vehicle,
      stats: stats ?? this.stats,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

@JsonSerializable()
class UserVerification {
  final bool idVerified;
  final bool phoneVerified;
  final bool emailVerified;
  final bool vehicleVerified;
  final DateTime? verifiedAt;

  UserVerification({
    this.idVerified = false,
    this.phoneVerified = false,
    this.emailVerified = false,
    this.vehicleVerified = false,
    this.verifiedAt,
  });

  factory UserVerification.fromJson(Map<String, dynamic> json) =>
      _$UserVerificationFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserVerificationToJson(this);

  bool get isFullyVerified =>
      idVerified && phoneVerified && emailVerified && vehicleVerified;
}

@JsonSerializable()
class TeslaVehicle {
  final String vin;
  final String model;
  final String displayName;
  final String? color;
  final int? batteryLevel;
  final int? range;
  final String? optionCodes;

  TeslaVehicle({
    required this.vin,
    required this.model,
    required this.displayName,
    this.color,
    this.batteryLevel,
    this.range,
    this.optionCodes,
  });

  factory TeslaVehicle.fromJson(Map<String, dynamic> json) =>
      _$TeslaVehicleFromJson(json);
  
  Map<String, dynamic> toJson() => _$TeslaVehicleToJson(this);
}

@JsonSerializable()
class UserStats {
  final int totalBookings;
  final int totalHostings;
  final double totalEnergyShared;
  final double totalEarnings;
  final int achievementCount;
  final int communityPoints;

  UserStats({
    this.totalBookings = 0,
    this.totalHostings = 0,
    this.totalEnergyShared = 0.0,
    this.totalEarnings = 0.0,
    this.achievementCount = 0,
    this.communityPoints = 0,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) =>
      _$UserStatsFromJson(json);
  
  Map<String, dynamic> toJson() => _$UserStatsToJson(this);
}

