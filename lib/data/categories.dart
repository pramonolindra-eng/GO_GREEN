/// Kategori sampah yang dipakai form upload & filter.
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
}

const List<ActivityCategory> kActivityCategories = [
  ActivityCategory(id: '1', name: 'Plastik', icon: '♻️', estimatedPoints: 20),
  ActivityCategory(id: '2', name: 'Organik', icon: '🍃', estimatedPoints: 10),
  ActivityCategory(id: '3', name: 'Kertas', icon: '📦', estimatedPoints: 15),
  ActivityCategory(id: '4', name: 'Elektronik', icon: '🔌', estimatedPoints: 30),
  ActivityCategory(id: '5', name: 'Logam', icon: '🥫', estimatedPoints: 25),
];

ActivityCategory categoryByName(String name) {
  return kActivityCategories.firstWhere(
    (c) => c.name == name,
    orElse: () => kActivityCategories.first,
  );
}
