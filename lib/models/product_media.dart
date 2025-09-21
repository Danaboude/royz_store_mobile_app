class ProductMedia {
  final String url;
  final String type; // 'image', 'video', 'youtube'

  ProductMedia({required this.url, required this.type});

  factory ProductMedia.fromJson(Map<String, dynamic> json) {
    final url = json['url'] ?? '';
    String type = 'image';
    if (url.endsWith('.mp4')) {
      type = 'video';
    } else if (url.contains('youtube.com') || url.contains('youtu.be')) {
      type = 'youtube';
    }
    return ProductMedia(
      url: url,
      type: type,
    );
  }
} 