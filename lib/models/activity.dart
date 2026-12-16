import 'dart:typed_data';

enum ActivityStatus {
  approved('approved'),
  processing('processing'),
  rejected('rejected'),
  resubmitRequired('resubmit_required'),
  failed('failed');

  const ActivityStatus(this.value);
  final String value;

  static const verified = ActivityStatus.approved;
  static const pending = ActivityStatus.processing;

  static ActivityStatus fromValue(String? value) {
    return switch (value) {
      'approved' || 'verified' => ActivityStatus.approved,
      'processing' || 'pending' => ActivityStatus.processing,
      'resubmit_required' => ActivityStatus.resubmitRequired,
      'failed' => ActivityStatus.failed,
      'rejected' => ActivityStatus.rejected,
      _ => ActivityStatus.rejected,
    };
  }

  String get label => switch (this) {
        ActivityStatus.approved => 'Disetujui',
        ActivityStatus.processing => 'Diproses',
        ActivityStatus.rejected => 'Ditolak',
        ActivityStatus.resubmitRequired => 'Foto perlu diambil ulang',
        ActivityStatus.failed => 'Gagal diproses',
      };
}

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
    this.capturedAt,
    this.latitude,
    this.longitude,
    this.locationAccuracyM,
    this.predictionLabel,
    this.predictedCategory,
    this.predictionConfidence,
  });

  final String id;
  final String? categoryId;
  final String category;
  final int points;
  final ActivityStatus status;
  final String date;
  final DateTime? createdAt;
  final String description;
  final String icon;
  final String? photoUrl;
  final Uint8List? localPhotoBytes;
  final double? weightKg;
  final String? rejectionReason;
  final DateTime? capturedAt;
  final double? latitude;
  final double? longitude;
  final double? locationAccuracyM;
  final String? predictionLabel;
  final String? predictedCategory;
  final double? predictionConfidence;

  bool get isVerified => status == ActivityStatus.approved;
  bool get isPending =>
      status == ActivityStatus.processing ||
      status == ActivityStatus.resubmitRequired;
  bool get isRejected => status == ActivityStatus.rejected;

  factory Activity.fromJson(Map<String, dynamic> json) {
    DateTime? dateValue(dynamic value) =>
        value == null ? null : DateTime.tryParse(value.toString());
    return Activity(
      id: '${json['id']}',
      categoryId: json['category_id']?.toString(),
      category: json['category'] as String? ?? '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      status: ActivityStatus.fromValue(json['status'] as String?),
      date: json['date'] as String? ?? '',
      createdAt: dateValue(json['created_at']),
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? '♻️',
      photoUrl: json['photo_url'] as String?,
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      rejectionReason: json['rejection_reason'] as String?,
      capturedAt: dateValue(json['captured_at']),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      locationAccuracyM: (json['location_accuracy_m'] as num?)?.toDouble(),
      predictionLabel: json['prediction_label'] as String?,
      predictedCategory: json['predicted_category'] as String?,
      predictionConfidence: (json['prediction_confidence'] as num?)?.toDouble(),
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
        'captured_at': capturedAt?.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'location_accuracy_m': locationAccuracyM,
        'prediction_label': predictionLabel,
        'predicted_category': predictedCategory,
        'prediction_confidence': predictionConfidence,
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
    DateTime? capturedAt,
    double? latitude,
    double? longitude,
    double? locationAccuracyM,
    String? predictionLabel,
    String? predictedCategory,
    double? predictionConfidence,
  }) =>
      Activity(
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
        capturedAt: capturedAt ?? this.capturedAt,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        locationAccuracyM: locationAccuracyM ?? this.locationAccuracyM,
        predictionLabel: predictionLabel ?? this.predictionLabel,
        predictedCategory: predictedCategory ?? this.predictedCategory,
        predictionConfidence: predictionConfidence ?? this.predictionConfidence,
      );
}
