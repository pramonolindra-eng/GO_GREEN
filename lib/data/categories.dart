/// Kategori pengajuan yang disediakan backend untuk classifier aktif.
class ActivityCategory {
  const ActivityCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.estimatedPoints,
  });

  final String id;
  final String name;
  final String icon;
  final int estimatedPoints;

  factory ActivityCategory.fromJson(Map<String, dynamic> json) {
    return ActivityCategory(
      id: '${json['id']}',
      name: json['name'] as String? ?? 'Lainnya',
      icon: json['icon'] as String? ?? '♻️',
      estimatedPoints: (json['base_points'] as num?)?.toInt() ?? 0,
    );
  }
}

const List<ActivityCategory> kActivityCategories = [
  ActivityCategory(id: '1', name: 'Plastik', icon: '♻️', estimatedPoints: 20),
  ActivityCategory(id: '2', name: 'Organik', icon: '🌱', estimatedPoints: 10),
  ActivityCategory(id: '3', name: 'Kertas', icon: '📄', estimatedPoints: 15),
  ActivityCategory(
      id: '4', name: 'Elektronik', icon: '🔋', estimatedPoints: 30),
  ActivityCategory(id: '5', name: 'Logam', icon: '♻️', estimatedPoints: 25),
  ActivityCategory(id: '6', name: 'Kaca', icon: '🫙', estimatedPoints: 20),
  ActivityCategory(id: '7', name: 'Lainnya', icon: '♻️', estimatedPoints: 5),
];

ActivityCategory categoryByName(String name) {
  return kActivityCategories.firstWhere(
    (category) => category.name == name,
    orElse: () => kActivityCategories.first,
  );
}
