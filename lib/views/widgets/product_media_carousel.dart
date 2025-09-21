import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../../models/product_media.dart';

class ProductMediaCarousel extends StatefulWidget {
  final List<ProductMedia> mediaList;
  final double? width;
  final double? height;
  const ProductMediaCarousel({super.key, required this.mediaList, this.width, this.height});

  @override
  State<ProductMediaCarousel> createState() => _ProductMediaCarouselState();
}

class _ProductMediaCarouselState extends State<ProductMediaCarousel> {
  late final PageController _pageController;
  Timer? _timer;
  int _currentIndex = 0;
  VideoPlayerController? _videoController;
  YoutubePlayerController? _youtubeController;
  bool _isVideo = false;
  bool _isYouTube = false;
  bool _showYouTubePlayer = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _initController(0);
    if (widget.mediaList.length > 1) {
      _startAutoScroll();
    }
  }

  String _getYouTubeId(String url) {
    // Fallback for extracting YouTube video ID from URL
    final uri = Uri.tryParse(url);
    if (uri == null) return '';
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments[0] : '';
    } else if (uri.host.contains('youtube.com')) {
      return uri.queryParameters['v'] ?? '';
    }
    return '';
  }

  void _initController(int index) {
    _disposeControllers();
    final media = widget.mediaList[index];
    _isVideo = false;
    _isYouTube = false;
    _showYouTubePlayer = false;
    if (media.type == 'video') {
      _isVideo = true;
      _videoController = VideoPlayerController.network(media.url)
        ..initialize().then((_) {
          setState(() {});
        });
    } else if (media.type == 'youtube') {
      _isYouTube = true;
      // Fix: Use YoutubePlayerParams and correct controller creation
      final videoId = _getYouTubeId(media.url);
      _youtubeController = YoutubePlayerController(
        params: YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
        ),
      );
      _youtubeController!.loadVideoById(videoId: videoId);
      // Remove addListener (not needed for youtube_player_iframe)
    }
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (!_pageController.hasClients) return;
      int nextPage = (_currentIndex + 1) % widget.mediaList.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  void _pauseAutoScroll() {
    _timer?.cancel();
  }

  void _resumeAutoScroll() {
    if (widget.mediaList.length > 1) {
      _startAutoScroll();
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _showYouTubePlayer = false;
      _initController(index);
    });
    _resumeAutoScroll();
  }

  void _disposeControllers() {
    _videoController?.dispose();
    _videoController = null;
    // No dispose needed for YoutubePlayerController in youtube_player_iframe
    _youtubeController = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _disposeControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.width ?? MediaQuery.of(context).size.width;
    final height = widget.height ?? width * 0.6;
    if (widget.mediaList.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: width,
        height: height,
        child: PageView.builder(
          controller: _pageController,
          itemCount: widget.mediaList.length,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, i) {
            final media = widget.mediaList[i];
            if (media.type == 'video') {
              if (i == _currentIndex && _videoController != null && _videoController!.value.isInitialized) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (_videoController!.value.isPlaying) {
                        _videoController!.pause();
                        _resumeAutoScroll();
                      } else {
                        _videoController!.play();
                        _pauseAutoScroll();
                      }
                    });
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AspectRatio(
                        aspectRatio: _videoController!.value.aspectRatio,
                        child: VideoPlayer(_videoController!),
                      ),
                      if (!_videoController!.value.isPlaying)
                        Container(
                          color: Colors.black26,
                          child: const Icon(Icons.play_circle_fill, color: Colors.white, size: 64),
                        ),
                    ],
                  ),
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            } else if (media.type == 'youtube') {
              if (i == _currentIndex) {
                if (_showYouTubePlayer && _youtubeController != null) {
                  return SizedBox(
                    width: width,
                    height: height,
                    child: YoutubePlayerScaffold(
                      controller: _youtubeController!,
                      builder: (context, player) => SizedBox(
                        width: width,
                        height: height,
                        child: player,
                      ),
                    ),
                  );
                } else {
                  // Show thumbnail with play button
                  final videoId = _getYouTubeId(media.url);
                  final thumbUrl = 'https://img.youtube.com/vi/$videoId/0.jpg';
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _showYouTubePlayer = true;
                        _pauseAutoScroll();
                      });
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.network(thumbUrl, width: width, height: height, fit: BoxFit.cover),
                        Container(
                          color: Colors.black26,
                          child: const Icon(Icons.play_circle_fill, color: Colors.white, size: 64),
                        ),
                      ],
                    ),
                  );
                }
              } else {
                // Show thumbnail for non-active YouTube slides
                final videoId = _getYouTubeId(media.url);
                final thumbUrl = 'https://img.youtube.com/vi/$videoId/0.jpg';
                return Image.network(thumbUrl, width: width, height: height, fit: BoxFit.cover);
              }
            } else {
              return CachedNetworkImage(
                imageUrl: media.url,
                width: width,
                height: height,
                fit: BoxFit.cover,
              );
            }
          },
        ),
      ),
    );
  }
} 