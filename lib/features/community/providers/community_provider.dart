import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/services/api_service_simple.dart';
import '../../../core/providers/auth_provider.dart';

/// Community state
class CommunityState {
  final List<CommunityPost> posts;
  final List<Achievement> achievements;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;

  CommunityState({
    this.posts = const [],
    this.achievements = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
  });

  CommunityState copyWith({
    List<CommunityPost>? posts,
    List<Achievement>? achievements,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    int? currentPage,
  }) {
    return CommunityState(
      posts: posts ?? this.posts,
      achievements: achievements ?? this.achievements,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

/// Community provider
class CommunityNotifier extends StateNotifier<CommunityState> {
  final ApiService _apiService;

  CommunityNotifier(this._apiService) : super(CommunityState());

  /// Load posts
  Future<void> loadPosts() async {
    state = state.copyWith(isLoading: true, error: null, currentPage: 1);

    try {
      final posts = await _apiService.getCommunityPosts(page: 1, limit: 20);
      state = state.copyWith(posts: posts, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load posts: ${e.toString()}',
      );
    }
  }

  /// Load more posts (pagination)
  Future<void> loadMorePosts() async {
    if (state.isLoadingMore) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final nextPage = state.currentPage + 1;
      final newPosts = await _apiService.getCommunityPosts(
        page: nextPage,
        limit: 20,
      );

      state = state.copyWith(
        posts: [...state.posts, ...newPosts],
        isLoadingMore: false,
        currentPage: nextPage,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  /// Load achievements
  Future<void> loadAchievements() async {
    try {
      final achievements = await _apiService.getAchievements();
      state = state.copyWith(achievements: achievements);
    } catch (e) {
      // Fail silently for achievements
    }
  }

  /// Create post
  Future<void> createPost(Map<String, dynamic> data) async {
    try {
      await _apiService.createPost(data);
      await loadPosts(); // Refresh feed
    } catch (e) {
      state = state.copyWith(error: 'Failed to create post: ${e.toString()}');
    }
  }

  /// Toggle like
  Future<void> toggleLike(String postId) async {
    // Optimistic update
    final updatedPosts = state.posts.map((post) {
      if (post.id == postId) {
        return CommunityPost(
          id: post.id,
          authorId: post.authorId,
          authorName: post.authorName,
          authorAvatar: post.authorAvatar,
          isVerified: post.isVerified,
          content: post.content,
          images: post.images,
          type: post.type,
          likeCount: post.isLiked ? post.likeCount - 1 : post.likeCount + 1,
          commentCount: post.commentCount,
          isLiked: !post.isLiked,
          tags: post.tags,
          achievement: post.achievement,
          createdAt: post.createdAt,
        );
      }
      return post;
    }).toList();

    state = state.copyWith(posts: updatedPosts);

    // API call
    try {
      final post = state.posts.firstWhere((p) => p.id == postId);
      if (post.isLiked) {
        await _apiService.likePost(postId);
      } else {
        await _apiService.unlikePost(postId);
      }
    } catch (e) {
      // Revert on error
      await loadPosts();
    }
  }
}

final communityProvider = StateNotifierProvider<CommunityNotifier, CommunityState>((ref) {
  final authState = ref.watch(authProvider);
  final token = authState.user != null ? 'token_placeholder' : null;
  
  return CommunityNotifier(ApiService(createDio(token)));
});

