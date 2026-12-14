/// Model artikel edukasi.
class Article {
  const Article({
    required this.id,
    required this.title,
    required this.category,
    required this.readTime,
    required this.image,
    required this.content,
    this.slug,
    this.readTimeMinutes,
    this.imageUrl,
    this.publishedAt,
    this.isBookmarked = false,
  });

  final String id;
  final String title;
  final String? slug;
  final String category;

  /// Label siap tampil, contoh: `5 menit`.
  final String readTime;
  final int? readTimeMinutes;

  /// Fallback emoji dari data/API.
  final String image;
  final String? imageUrl;
  final String content;
  final DateTime? publishedAt;
  final bool isBookmarked;

  factory Article.fromJson(Map<String, dynamic> json) {
    final publishedRaw = json['published_at'];
    return Article(
      id: '${json['id']}',
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String?,
      category: json['category'] as String? ?? '',
      readTime: json['readTime'] as String? ??
          (json['read_time_minutes'] != null
              ? '${json['read_time_minutes']} menit'
              : ''),
      readTimeMinutes: (json['read_time_minutes'] as num?)?.toInt(),
      image: json['image'] as String? ?? '📰',
      imageUrl: json['image_url'] as String?,
      content: json['content'] as String? ?? '',
      publishedAt: publishedRaw == null
          ? null
          : DateTime.tryParse(publishedRaw.toString()),
      isBookmarked: json['is_bookmarked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'slug': slug,
        'category': category,
        'readTime': readTime,
        'read_time_minutes': readTimeMinutes,
        'image': image,
        'image_url': imageUrl,
        'content': content,
        'published_at': publishedAt?.toIso8601String(),
        'is_bookmarked': isBookmarked,
      };

  Article copyWith({
    String? id,
    String? title,
    String? slug,
    String? category,
    String? readTime,
    int? readTimeMinutes,
    String? image,
    String? imageUrl,
    String? content,
    DateTime? publishedAt,
    bool? isBookmarked,
  }) {
    return Article(
      id: id ?? this.id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      category: category ?? this.category,
      readTime: readTime ?? this.readTime,
      readTimeMinutes: readTimeMinutes ?? this.readTimeMinutes,
      image: image ?? this.image,
      imageUrl: imageUrl ?? this.imageUrl,
      content: content ?? this.content,
      publishedAt: publishedAt ?? this.publishedAt,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
