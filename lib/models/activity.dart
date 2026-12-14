import 'dart:typed_data';

/// Status verifikasi sebuah aktivitas.
enum ActivityStatus {
  verified('verified'),
  pending('pending'),
  rejected('rejected');

  const ActivityStatus(this.value);

  /// Nilai string yang dipakai API dan `DummyData`.
  final String value;

  static ActivityStatus fromValue(String? value) {
    switch (value) {
      case 'verified':
        return ActivityStatus.verified;
      case 'pending':
        return ActivityStatus.pending;
      default:
        return ActivityStatus.rejected;
    }
  }

  String get label {
    switch (this) {
      case ActivityStatus.verified:
        return 'Terverifikasi';
      case ActivityStatus.pending:
        return 'Menunggu';
      case ActivityStatus.rejected:
        return 'Ditolak';
    }
  }
}

/// Model aktivitas pengumpulan sampah.
///
/// Key JSON mengikuti kontrak API (`docs/backend/api-contract.md`) dan
/// `DummyData.activities` agar tampilan tidak perlu diubah.
class Activity {
  const Activity({
    required this.id,
    required this.category,
    required this.points,
    required this.status,
    required this.date,
    required this.description,
    required this.icon,
    this.categoryId,
    this.createdAt,
    this.photoUrl,
    this.localPhotoBytes,
    this.weightKg,
    this.rejectionReason,
  });

  final String id;
  final String? categoryId;
  final String category;
  final int points;
  final ActivityStatus status;

  /// Tanggal siap tampil, contoh: `10 Sep 2026`.
  final String date;
  final DateTime? createdAt;
  final String description;

  /// Fallback emoji dari data/API (tampilan baru memakai ikon).
  final String icon;
  final String? photoUrl;
  final Uint8List? localPhotoBytes;
  final double? weightKg;
  final String? rejectionReason;

  bool get isVerified => status == ActivityStatus.verified;
  bool get isPending => status == ActivityStatus.pending;
  bool get isRejected => status == ActivityStatus.rejected;

  factory Activity.fromJson(Map<String, dynamic> json) {
    final createdAtRaw = json['created_at'];
    return Activity(
      id: '${json['id']}',
      categoryId: json['category_id']?.toString(),
      category: json['category'] as String? ?? '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      status: ActivityStatus.fromValue(json['status'] as String?),
      date: json['date'] as String? ?? '',
      createdAt: createdAtRaw == null
          ? null
          : DateTime.tryParse(createdAtRaw.toString()),
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? '♻️',
      photoUrl: json['photo_url'] as String?,
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      rejectionReason: json['rejection_reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_id': categoryId,
        'category': category,
        'points': points,
        'status': status.value,
        'date': date,
        'created_at': createdAt?.toIso8601String(),
        'description': description,
        'icon': icon,
        'photo_url': photoUrl,
        'weight_kg': weightKg,
        'rejection_reason': rejectionReason,
      };

  Activity copyWith({
    String? id,
    String? categoryId,
    String? category,
    int? points,
    ActivityStatus? status,
    String? date,
    DateTime? createdAt,
    String? description,
    String? icon,
    String? photoUrl,
    Uint8List? localPhotoBytes,
    double? weightKg,
    String? rejectionReason,
  }) {
    return Activity(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      points: points ?? this.points,
      status: status ?? this.status,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      photoUrl: photoUrl ?? this.photoUrl,
      localPhotoBytes: localPhotoBytes ?? this.localPhotoBytes,
      weightKg: weightKg ?? this.weightKg,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}
