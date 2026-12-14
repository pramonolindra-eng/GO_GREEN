import '../models/models.dart';
import 'dummy_data.dart';

/// Mengubah data statis [DummyData] menjadi model typed.
///
/// Dipakai sebagai data awal sebelum backend tersambung.
class SeedData {
  const SeedData._();

  static User user() => User(
        id: '1',
        name: DummyData.userName,
        email: DummyData.userEmail,
        points: DummyData.userPoints,
        level: DummyData.userLevel,
        totalActivities: DummyData.totalActivities,
        totalWeightKg: DummyData.totalWeightKg.toDouble(),
      );

  static List<Activity> activities() =>
      DummyData.activities.map(Activity.fromJson).toList();

  static List<Reward> rewards() =>
      DummyData.rewards.map(Reward.fromJson).toList();

  static List<Article> articles() =>
      DummyData.articles.map(Article.fromJson).toList();
}
