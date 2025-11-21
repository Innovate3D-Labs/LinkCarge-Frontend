import 'package:json_annotation/json_annotation.dart';

part 'review_model.g.dart';

/// Represents a review for a charger or user
@JsonSerializable()
class Review {
  final String id;
  final String bookingId;
  final String chargerId;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final double rating;
  final String? comment;
  final List<String> tags;
  final ReviewResponse? response;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.bookingId,
    required this.chargerId,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.rating,
    this.comment,
    this.tags = const [],
    this.response,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) =>
      _$ReviewFromJson(json);
  
  Map<String, dynamic> toJson() => _$ReviewToJson(this);
}

@JsonSerializable()
class ReviewResponse {
  final String comment;
  final DateTime createdAt;

  ReviewResponse({
    required this.comment,
    required this.createdAt,
  });

  factory ReviewResponse.fromJson(Map<String, dynamic> json) =>
      _$ReviewResponseFromJson(json);
  
  Map<String, dynamic> toJson() => _$ReviewResponseToJson(this);
}

