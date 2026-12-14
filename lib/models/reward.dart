/// Model reward yang bisa ditukar dengan poin.
class Reward {
  const Reward({
    required this.id,
    required this.title,
    required this.points,
    required this.stock,
    required this.description,
    required this.image,
    this.imageUrl,
  });

  final String id;
  final String title;

  /// Harga reward dalam poin (key API: `points`).
  final int points;
  final int stock;
  final String description;

  /// Fallback emoji dari data/API.
  final String image;
  final String? imageUrl;

  bool get isAvailable => stock > 0;

  bool canRedeem(int userPoints) => isAvailable && userPoints >= points;

  /// Berapa poin yang masih kurang (0 jika sudah cukup).
  int pointsShortfall(int userPoints) {
    final diff = points - userPoints;
    return diff > 0 ? diff : 0;
  }

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      id: '${json['id']}',
      title: json['title'] as String? ?? '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      description: json['description'] as String? ?? '',
      image: json['image'] as String? ?? '🎁',
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'points': points,
        'stock': stock,
        'description': description,
        'image': image,
        'image_url': imageUrl,
      };

  Reward copyWith({
    String? id,
    String? title,
    int? points,
    int? stock,
    String? description,
    String? image,
    String? imageUrl,
  }) {
    return Reward(
      id: id ?? this.id,
      title: title ?? this.title,
      points: points ?? this.points,
      stock: stock ?? this.stock,
      description: description ?? this.description,
      image: image ?? this.image,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
