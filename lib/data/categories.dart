/// Kategori sampah yang dipakai form upload & filter.
class ActivityCategory {
  const ActivityCategory({
    required this.name,
    required this.icon,
    required this.estimatedPoints,
  });

  final String name;
  final String icon;
  final int estimatedPoints;
}

const List<ActivityCategory> kActivityCategories = [
  ActivityCategory(name: 'Plastik', icon: '♻️', estimatedPoints: 20),
  ActivityCategory(name: 'Organik', icon: '🍃', estimatedPoints: 10),
  ActivityCategory(name: 'Kertas', icon: '📦', estimatedPoints: 15),
  ActivityCategory(name: 'Elektronik', icon: '🔌', estimatedPoints: 30),
  ActivityCategory(name: 'Logam', icon: '🥫', estimatedPoints: 25),
];

ActivityCategory categoryByName(String name) {
  return kActivityCategories.firstWhere(
    (c) => c.name == name,
    orElse: () => kActivityCategories.first,
  );
}
