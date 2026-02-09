class BannerItem {
  final String placement;
  final String imageUrl;
  final String redirectUrl;

  BannerItem({
    required this.placement,
    required this.imageUrl,
    required this.redirectUrl,
  });

  factory BannerItem.fromJson(Map<String, dynamic> json) {
    return BannerItem(
      placement: json['placement'] as String,
      imageUrl: json['imageUrl'] as String,
      redirectUrl: json['redirectUrl'] as String,
    );
  }
}
