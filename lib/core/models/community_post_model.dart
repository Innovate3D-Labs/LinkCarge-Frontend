import 'package:json_annotation/json_annotation.dart';

part 'community_post_model.g.dart';

/// Represents a community feed post
@JsonSerializable()
class CommunityPost {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final bool isVerified;
  final String content;
  final List<String> images;
  final PostType type;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final List<String> tags;
  final Achievement? achievement;
  final DateTime createdAt;

  CommunityPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    this.isVerified = false,
    required this.content,
    this.images = const [],
    required this.type,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.tags = const [],
    this.achievement,
    required this.createdAt,
  });

  factory CommunityPost.fromJson(Map<String, dynamic> json) =>
      _$CommunityPostFromJson(json);
  
  Map<String, dynamic> toJson() => _$CommunityPostToJson(this);
}

enum PostType {
  @JsonValue('regular')
  regular,
  @JsonValue('achievement')
  achievement,
  @JsonValue('milestone')
  milestone,
  @JsonValue('tip')
  tip,
}

@JsonSerializable()
class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final String badgeColor;
  final int points;

  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.badgeColor,
    required this.points,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) =>
      _$AchievementFromJson(json);
  
  Map<String, dynamic> toJson() => _$AchievementToJson(this);
}

