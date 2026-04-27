import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/post.dart';
import '../utils/globals.dart';

class DetailScreen extends StatelessWidget {
  final Post post;

  const DetailScreen({super.key, required this.post});

  Future<void> _downloadHighRes() async {
    if (post.mediaRawUrl == null) {
      showGlobalSnackBar('No high-res image available.');
      return;
    }

    final url = Uri.parse(post.mediaRawUrl!);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      showGlobalSnackBar('Could not launch URL.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Center(
        child: Hero(
          tag: 'post_image_${post.id}',
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 1. Immediately display thumbnail from cache (if any)
              if (post.mediaThumbUrl != null)
                CachedNetworkImage(
                  imageUrl: post.mediaThumbUrl!,
                  fit: BoxFit.contain,
                  width: double.infinity,
                ),
              // 2. Asynchronously fetch and fade in the mobile_url
              if (post.mediaMobileUrl != null)
                CachedNetworkImage(
                  imageUrl: post.mediaMobileUrl!,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  // Mobile images are around 1080x1080, setting memCacheWidth for safety
                  memCacheWidth: 1080,
                  fadeInDuration: const Duration(milliseconds: 500),
                  // If mobile image fails to load (e.g. offline), silently fail and keep showing the thumbnail
                  errorWidget: (context, url, error) => const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: _downloadHighRes,
            icon: const Icon(Icons.download),
            label: const Text('Download High-Res'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
