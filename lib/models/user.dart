/// Model pengguna aplikasi.
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.points,
    required this.level,
    this.totalActivities = 0,
    this.totalWeightKg = 0,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String email;
  final int points;
  final String level;
  final int totalActivities;
  final double totalWeightKg;
  final String? avatarUrl;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: '${json['id'] ?? ''}',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      level: json['level'] as String? ?? 'Pemula',
      totalActivities: (json['total_activities'] as num?)?.toInt() ?? 0,
      totalWeightKg: (json['total_weight_kg'] as num?)?.toDouble() ?? 0,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'points': points,
        'level': level,
        'total_activities': totalActivities,
        'total_weight_kg': totalWeightKg,
        'avatar_url': avatarUrl,
      };

  User copyWith({
    String? id,
    String? name,
    String? email,
    int? points,
    String? level,
    int? totalActivities,
    double? totalWeightKg,
    String? avatarUrl,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      points: points ?? this.points,
      level: level ?? this.level,
      totalActivities: totalActivities ?? this.totalActivities,
      totalWeightKg: totalWeightKg ?? this.totalWeightKg,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
