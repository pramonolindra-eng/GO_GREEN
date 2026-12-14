import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/data/dummy_data.dart';
import 'package:go_green/data/seed_data.dart';
import 'package:go_green/models/models.dart';

void main() {
  group('Activity', () {
    test('fromJson memetakan key DummyData', () {
      final activity = Activity.fromJson(DummyData.activities.first);

      expect(activity.id, isNotEmpty);
      expect(activity.category, 'Plastik');
      expect(activity.points, 20);
      expect(activity.status, ActivityStatus.verified);
      expect(activity.description, isNotEmpty);
      expect(activity.date, isNotEmpty);
    });

    test('status yang tidak dikenal dianggap rejected', () {
      expect(ActivityStatus.fromValue('unknown'), ActivityStatus.rejected);
      expect(ActivityStatus.fromValue(null), ActivityStatus.rejected);
      expect(ActivityStatus.fromValue('pending'), ActivityStatus.pending);
    });

    test('round-trip toJson -> fromJson tetap sama', () {
      final original = Activity.fromJson(DummyData.activities[2]);
      final copy = Activity.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.status, original.status);
      expect(copy.points, original.points);
      expect(copy.category, original.category);
    });
  });

  group('Reward', () {
    test('fromJson dan aturan redeem', () {
      final reward = Reward.fromJson(DummyData.rewards.first);

      expect(reward.title, 'Voucher GoPay 20K');
      expect(reward.points, 500);
      expect(reward.stock, 50);
      expect(reward.canRedeem(1250), isTrue);
      expect(reward.canRedeem(100), isFalse);
      expect(reward.pointsShortfall(100), 400);
      expect(reward.pointsShortfall(1250), 0);
    });

    test('stok habis tidak bisa ditukar walau poin cukup', () {
      final reward = Reward.fromJson(DummyData.rewards.first)
          .copyWith(stock: 0);

      expect(reward.isAvailable, isFalse);
      expect(reward.canRedeem(99999), isFalse);
    });
  });

  group('Article', () {
    test('fromJson memetakan readTime dan content', () {
      final article = Article.fromJson(DummyData.articles.first);

      expect(article.title, 'Cara Memilah Sampah Rumah Tangga');
      expect(article.category, 'Panduan');
      expect(article.readTime, '5 menit');
      expect(article.content, isNotEmpty);
      expect(article.isBookmarked, isFalse);
    });

    test('fallback readTime dari read_time_minutes', () {
      final article = Article.fromJson({
        'id': 9,
        'title': 'Judul',
        'category': 'Tips',
        'read_time_minutes': 7,
        'content': 'isi',
      });

      expect(article.readTime, '7 menit');
      expect(article.readTimeMinutes, 7);
    });
  });

  group('User', () {
    test('fromJson memakai snake_case API', () {
      final user = User.fromJson({
        'id': 1,
        'name': 'Fernando Kinansyah',
        'email': 'rawr@gmail.com',
        'points': 1250,
        'level': 'Eco Warrior',
        'total_activities': 24,
        'total_weight_kg': 18,
      });

      expect(user.points, 1250);
      expect(user.totalActivities, 24);
      expect(user.totalWeightKg, 18.0);
    });
  });

  group('SeedData', () {
    test('menghasilkan model dari DummyData', () {
      expect(SeedData.user().name, DummyData.userName);
      expect(SeedData.activities(), hasLength(DummyData.activities.length));
      expect(SeedData.rewards(), hasLength(DummyData.rewards.length));
      expect(SeedData.articles(), hasLength(DummyData.articles.length));
    });
  });
}
