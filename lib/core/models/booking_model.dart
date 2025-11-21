import 'package:json_annotation/json_annotation.dart';

part 'booking_model.g.dart';

/// Represents a charging session booking
@JsonSerializable()
class Booking {
  final String id;
  final String chargerId;
  final String guestId;
  final String hostId;
  final DateTime startDate;
  final DateTime endDate;
  final BookingStatus status;
  final double pricePerKwh;
  final double? energyDelivered;
  final double totalAmount;
  final double platformFee;
  final PaymentInfo? payment;
  final SessionInfo? session;
  final String? cancellationReason;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Booking({
    required this.id,
    required this.chargerId,
    required this.guestId,
    required this.hostId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.pricePerKwh,
    this.energyDelivered,
    required this.totalAmount,
    required this.platformFee,
    this.payment,
    this.session,
    this.cancellationReason,
    this.cancelledAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
  
  Map<String, dynamic> toJson() => _$BookingToJson(this);

  /// Get booking duration in hours
  double get durationHours {
    return endDate.difference(startDate).inHours.toDouble();
  }

  /// Check if booking is active
  bool get isActive {
    return status == BookingStatus.confirmed || status == BookingStatus.inProgress;
  }

  /// Check if booking can be cancelled
  bool get canBeCancelled {
    return status == BookingStatus.pending || status == BookingStatus.confirmed;
  }

  /// Get status color
  String get statusColor {
    switch (status) {
      case BookingStatus.pending:
        return '#F59E0B'; // warning
      case BookingStatus.confirmed:
        return '#3B82F6'; // info
      case BookingStatus.inProgress:
        return '#10B981'; // success
      case BookingStatus.completed:
        return '#10B981'; // success
      case BookingStatus.cancelled:
        return '#6B7280'; // gray
      case BookingStatus.failed:
        return '#EF4444'; // error
    }
  }

  /// Copy with method
  Booking copyWith({
    String? id,
    String? chargerId,
    String? guestId,
    String? hostId,
    DateTime? startDate,
    DateTime? endDate,
    BookingStatus? status,
    double? pricePerKwh,
    double? energyDelivered,
    double? totalAmount,
    double? platformFee,
    PaymentInfo? payment,
    SessionInfo? session,
    String? cancellationReason,
    DateTime? cancelledAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Booking(
      id: id ?? this.id,
      chargerId: chargerId ?? this.chargerId,
      guestId: guestId ?? this.guestId,
      hostId: hostId ?? this.hostId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      pricePerKwh: pricePerKwh ?? this.pricePerKwh,
      energyDelivered: energyDelivered ?? this.energyDelivered,
      totalAmount: totalAmount ?? this.totalAmount,
      platformFee: platformFee ?? this.platformFee,
      payment: payment ?? this.payment,
      session: session ?? this.session,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum BookingStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('confirmed')
  confirmed,
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('completed')
  completed,
  @JsonValue('cancelled')
  cancelled,
  @JsonValue('failed')
  failed,
}

@JsonSerializable()
class PaymentInfo {
  final String paymentMethodId;
  final String paymentIntentId;
  final String status;
  final DateTime? paidAt;

  PaymentInfo({
    required this.paymentMethodId,
    required this.paymentIntentId,
    required this.status,
    this.paidAt,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) =>
      _$PaymentInfoFromJson(json);
  
  Map<String, dynamic> toJson() => _$PaymentInfoToJson(this);
}

@JsonSerializable()
class SessionInfo {
  final DateTime? startedAt;
  final DateTime? endedAt;
  final double? startBatteryLevel;
  final double? endBatteryLevel;
  final double? energyDelivered;
  final double? peakPowerKw;
  final int? durationMinutes;

  SessionInfo({
    this.startedAt,
    this.endedAt,
    this.startBatteryLevel,
    this.endBatteryLevel,
    this.energyDelivered,
    this.peakPowerKw,
    this.durationMinutes,
  });

  factory SessionInfo.fromJson(Map<String, dynamic> json) =>
      _$SessionInfoFromJson(json);
  
  Map<String, dynamic> toJson() => _$SessionInfoToJson(this);
}

