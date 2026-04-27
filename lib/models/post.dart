class Post {
  final String id;
  final String? mediaThumbUrl;
  final String? mediaMobileUrl;
  final String? mediaRawUrl;
  final int likeCount;
  final bool isLikedByMe;

  Post({
    required this.id,
    this.mediaThumbUrl,
    this.mediaMobileUrl,
    this.mediaRawUrl,
    required this.likeCount,
    required this.isLikedByMe,
  });

  factory Post.fromJson(Map<String, dynamic> json, String currentUserId) {
    final userLikes = json['user_likes'] as List<dynamic>? ?? [];
    bool isLiked = userLikes.any((element) => element['user_id'] == currentUserId);

    return Post(
      id: json['id'] as String,
      mediaThumbUrl: json['media_thumb_url'] as String?,
      mediaMobileUrl: json['media_mobile_url'] as String?,
      mediaRawUrl: json['media_raw_url'] as String?,
      likeCount: json['like_count'] as int? ?? 0,
      isLikedByMe: isLiked,
    );
  }

  Post copyWith({
    String? id,
    String? mediaThumbUrl,
    String? mediaMobileUrl,
    String? mediaRawUrl,
    int? likeCount,
    bool? isLikedByMe,
  }) {
    return Post(
      id: id ?? this.id,
      mediaThumbUrl: mediaThumbUrl ?? this.mediaThumbUrl,
      mediaMobileUrl: mediaMobileUrl ?? this.mediaMobileUrl,
      mediaRawUrl: mediaRawUrl ?? this.mediaRawUrl,
      likeCount: likeCount ?? this.likeCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
    );
  }
}
