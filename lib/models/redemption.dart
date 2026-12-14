import '../models/reward.dart';

/// Catatan penukaran reward oleh pengguna.
class Redemption {
  const Redemption({
    required this.id,
    required this.reward,
    required this.pointsSpent,
    required this.createdAt,
    this.code,
  });

  final String id;
  final Reward reward;
  final int pointsSpent;
  final DateTime createdAt;
  final String? code;

  factory Redemption.fromJson(Map<String, dynamic> json) {
    final createdRaw = json['created_at'];
    return Redemption(
      id: '${json['id']}',
      reward: Reward.fromJson(
        Map<String, dynamic>.from(json['reward'] as Map? ?? const {}),
      ),
      pointsSpent: (json['points_spent'] as num?)?.toInt() ?? 0,
      createdAt: createdRaw == null
          ? DateTime.now()
          : DateTime.tryParse(createdRaw.toString()) ?? DateTime.now(),
      code: json['code'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'reward': reward.toJson(),
        'points_spent': pointsSpent,
        'created_at': createdAt.toIso8601String(),
        'code': code,
      };
}
