import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/post.dart';
import '../screens/detail_screen.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback onLikeToggle;

  const PostCard({super.key, required this.post, required this.onLikeToggle});

  @override
  Widget build(BuildContext context) {
    // 1. Constraint: RepaintBoundary to protect GPU from shadow recalculation
    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailScreen(post: post)),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            // 2. Heavy BoxShadow simulating high-end UI
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 40,
                spreadRadius: 5,
                offset: const Offset(0, 20),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                spreadRadius: 2,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 3. Image with memCacheWidth and Hero animation
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Hero(
                  tag: 'post_image_${post.id}',
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: post.mediaThumbUrl != null
                        ? CachedNetworkImage(
                            imageUrl: post.mediaThumbUrl!,
                            fit: BoxFit.cover,
                            // Constraint: OOM Prevention via memCacheWidth matching UI
                            // 300 is a safe width for memory that keeps resolution looking decent
                            memCacheWidth: 300,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[200],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.image,
                              size: 50,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                ),
              ),
              // Bottom Action Bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            post.isLikedByMe
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: post.isLikedByMe ? Colors.red : Colors.grey,
                            size: 32,
                          ),
                          onPressed: onLikeToggle,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${post.likeCount}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const Icon(Icons.share, color: Colors.grey),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
