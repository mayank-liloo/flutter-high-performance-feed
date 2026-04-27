import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/post.dart';
import '../utils/globals.dart';

const String currentUserId = 'user_123';
const int pageSize = 10;

class FeedState {
  final List<Post> posts;
  final bool isLoading;
  final bool hasMore;
  final String? error;

  FeedState({
    required this.posts,
    required this.isLoading,
    required this.hasMore,
    this.error,
  });

  FeedState copyWith({
    List<Post>? posts,
    bool? isLoading,
    bool? hasMore,
    String? error,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
    );
  }
}

class FeedNotifier extends Notifier<FeedState> {
  final Map<String, Timer> _debounceTimers = {};
  final Map<String, bool> _lastSyncedLikeState = {};

  @override
  FeedState build() {
    ref.onDispose(() {
      for (var timer in _debounceTimers.values) {
        timer.cancel();
      }
    });
    Future.microtask(() => fetchPosts());
    return FeedState(posts: [], isLoading: false, hasMore: true);
  }

  Future<void> fetchPosts({bool refresh = false}) async {
    if (state.isLoading) return;
    if (!state.hasMore && !refresh) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final offset = refresh ? 0 : state.posts.length;

      final data = await Supabase.instance.client
          .from('posts')
          .select('*, user_likes!left(user_id)')
          .order('created_at', ascending: false)
          .range(offset, offset + pageSize - 1);

      final newPosts = (data as List).map((json) => Post.fromJson(json, currentUserId)).toList();

      for (var post in newPosts) {
        if (!_lastSyncedLikeState.containsKey(post.id) || refresh) {
          _lastSyncedLikeState[post.id] = post.isLikedByMe;
        }
      }

      state = state.copyWith(
        posts: refresh ? newPosts : [...state.posts, ...newPosts],
        isLoading: false,
        hasMore: newPosts.length == pageSize,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refresh() async {
    return fetchPosts(refresh: true);
  }

  void toggleLike(String postId) {
    // 1. Optimistic UI update
    final postIndex = state.posts.indexWhere((p) => p.id == postId);
    if (postIndex == -1) return;

    final post = state.posts[postIndex];
    final newIsLiked = !post.isLikedByMe;
    final newLikeCount = post.likeCount + (newIsLiked ? 1 : -1);

    final updatedPost = post.copyWith(
      isLikedByMe: newIsLiked,
      likeCount: newLikeCount,
    );

    final updatedPosts = List<Post>.from(state.posts);
    updatedPosts[postIndex] = updatedPost;

    state = state.copyWith(posts: updatedPosts);

    // 2. Debounce Network Call
    _debounceTimers[postId]?.cancel();
    _debounceTimers[postId] = Timer(const Duration(milliseconds: 800), () {
      _syncLikeWithServer(postId, updatedPost);
    });
  }

  Future<void> _syncLikeWithServer(String postId, Post currentLocalPost) async {
    final syncedState = _lastSyncedLikeState[postId] ?? false;

    // If net result is no change, skip network request
    if (currentLocalPost.isLikedByMe == syncedState) {
      return;
    }

    try {
      await Supabase.instance.client.rpc('toggle_like', params: {
        'p_post_id': postId,
        'p_user_id': currentUserId,
      });

      // Update sync state on success
      _lastSyncedLikeState[postId] = currentLocalPost.isLikedByMe;
    } catch (e) {
      // Revert UI on offline/error
      showGlobalSnackBar('Failed to update like. You might be offline.');
      
      final postIndex = state.posts.indexWhere((p) => p.id == postId);
      if (postIndex != -1) {
        final post = state.posts[postIndex];
        final revertedPost = post.copyWith(
          isLikedByMe: syncedState,
          likeCount: post.likeCount + (syncedState ? 1 : -1), // Revert the count
        );
        final revertedPosts = List<Post>.from(state.posts);
        revertedPosts[postIndex] = revertedPost;
        state = state.copyWith(posts: revertedPosts);
      }
    }
  }
}

final feedProvider = NotifierProvider<FeedNotifier, FeedState>(() {
  return FeedNotifier();
});
