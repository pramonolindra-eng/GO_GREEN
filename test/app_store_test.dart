import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/models/models.dart';
import 'package:go_green/state/state.dart';

void main() {
  group('AppStore seeded', () {
    test('memuat data awal dari SeedData', () {
      final store = AppStore.seeded();

      expect(store.points, greaterThan(0));
      expect(store.activities, hasLength(5));
      expect(store.rewards, hasLength(6));
      expect(store.articles, hasLength(4));
      expect(store.verifiedCount, 3);
      expect(store.pendingCount, 1);
      expect(store.rejectedCount, 1);
    });

    test('filter status dan pencarian berjalan', () {
      final store = AppStore.seeded();

      expect(store.activitiesByStatus(ActivityStatus.pending), hasLength(1));
      expect(store.activitiesByStatus(ActivityStatus.verified), hasLength(3));
      expect(store.activitiesByStatus(null), hasLength(5));
      expect(store.searchActivities('plastik'), isNotEmpty);
      expect(
        store.filterActivities(status: ActivityStatus.verified),
        hasLength(3),
      );
      expect(
        store.filterActivities(
          status: ActivityStatus.verified,
          query: 'plastik',
        ),
        isNotEmpty,
      );
      expect(
        store.filterActivities(query: 'tidak-ada-kata-ini'),
        isEmpty,
      );
      expect(store.filterActivities(status: ActivityStatus.rejected),
          hasLength(1));
      expect(store.searchArticles('kompos'), hasLength(1));
      expect(store.articlesByCategory('Tips'), hasLength(2));
      expect(store.articlesByCategory('Semua'), hasLength(4));
    });
  });

  group('AppStore mutations', () {
    test('addActivity menambah pending di urutan atas tanpa ubah poin', () {
      final store = AppStore.seeded();
      var notifications = 0;
      store.addListener(() => notifications++);

      final before = store.activities.length;
      final pointsBefore = store.points;

      final activity = store.addActivity(
        category: 'Plastik',
        description: 'Botol di halaman',
        weightKg: 1.5,
      );

      expect(store.activities, hasLength(before + 1));
      expect(store.activities.first.id, activity.id);
      expect(activity.status, ActivityStatus.pending);
      expect(activity.points, 20);
      expect(store.points, pointsBefore);
      expect(notifications, 1);
    });

    test('verifyActivity mengkredit poin, berat, dan level', () {
      final store = AppStore.seeded();
      final created = store.addActivity(
        category: 'Elektronik',
        description: 'Charger rusak',
        weightKg: 2,
      );

      final pointsBefore = store.points;
      final weightBefore = store.totalWeightKg;

      final ok = store.verifyActivity(created.id);

      expect(ok, isTrue);
      expect(store.points, pointsBefore + 30);
      expect(store.totalWeightKg, weightBefore + 2);
      expect(
        store.activities.firstWhere((a) => a.id == created.id).status,
        ActivityStatus.verified,
      );
      // Verifikasi kedua kali harus ditolak.
      expect(store.verifyActivity(created.id), isFalse);
    });

    test('rejectActivity menolak tanpa menambah poin', () {
      final store = AppStore.seeded();
      final created = store.addActivity(
        category: 'Kertas',
        description: 'Kardus',
      );
      final pointsBefore = store.points;

      expect(store.rejectActivity(created.id, reason: 'Foto buram'), isTrue);
      expect(store.points, pointsBefore);

      final rejected = store.activities.firstWhere((a) => a.id == created.id);
      expect(rejected.status, ActivityStatus.rejected);
      expect(rejected.rejectionReason, 'Foto buram');
    });

    test('id tidak ditemukan mengembalikan false', () {
      final store = AppStore.seeded();

      expect(store.verifyActivity('tidak-ada'), isFalse);
      expect(store.rejectActivity('tidak-ada'), isFalse);
    });
  });

  group('AppStore redeem', () {
    test('berhasil memotong poin dan stok', () {
      final store = AppStore.seeded();
      final reward = store.rewards.firstWhere((r) => r.points == 500);
      final pointsBefore = store.points;
      final stockBefore = reward.stock;
      var notifications = 0;
      store.addListener(() => notifications++);

      final result = store.redeem(reward);

      expect(result.isSuccess, isTrue);
      expect(result.pointsLeft, pointsBefore - 500);
      expect(store.points, pointsBefore - 500);
      expect(
        store.rewards.firstWhere((r) => r.id == reward.id).stock,
        stockBefore - 1,
      );
      expect(store.redemptions, hasLength(1));
      expect(store.redemptions.first.reward.id, reward.id);
      expect(store.redemptions.first.pointsSpent, 500);
      expect(notifications, 1);
    });

    test('gagal bila poin kurang dan state tidak berubah', () {
      final store = AppStore(
        user: const User(
          id: '1',
          name: 'Test',
          email: 'test@example.com',
          points: 100,
          level: 'Pemula',
        ),
        rewards: [
          const Reward(
            id: '1',
            title: 'Tumbler Eco',
            points: 800,
            stock: 5,
            description: 'Tumbler',
            image: '🥤',
          ),
        ],
        activities: const [],
        articles: const [],
      );

      final result = store.redeem(store.rewards.first);

      expect(result.status, RedeemStatus.insufficientPoints);
      expect(store.points, 100);
      expect(store.rewards.first.stock, 5);
      expect(store.redemptions, isEmpty);
    });

    test('gagal bila stok habis', () {
      final store = AppStore(
        user: const User(
          id: '1',
          name: 'Test',
          email: 'test@example.com',
          points: 5000,
          level: 'Eco Warrior',
        ),
        rewards: [
          const Reward(
            id: '1',
            title: 'Habis',
            points: 100,
            stock: 0,
            description: '-',
            image: '🎁',
          ),
        ],
        activities: const [],
        articles: const [],
      );

      final result = store.redeem(store.rewards.first);

      expect(result.status, RedeemStatus.outOfStock);
      expect(store.points, 5000);
    });

    test('reward tidak ditemukan', () {
      final store = AppStore.seeded();
      final result = store.redeem(
        const Reward(
          id: 'tidak-ada',
          title: 'Ghost',
          points: 10,
          stock: 1,
          description: '-',
          image: '👻',
        ),
      );

      expect(result.status, RedeemStatus.notFound);
      expect(store.points, 1250);
    });

    test('penukaran berulang gagal setelah poin tidak cukup', () {
      final store = AppStore(
        user: const User(
          id: '1',
          name: 'Test',
          email: 'test@example.com',
          points: 600,
          level: 'Penjaga Bumi',
        ),
        rewards: [
          const Reward(
            id: '1',
            title: 'Voucher',
            points: 500,
            stock: 10,
            description: '-',
            image: '🎁',
          ),
        ],
        activities: const [],
        articles: const [],
      );

      expect(store.redeem(store.rewards.first).isSuccess, isTrue);
      expect(store.points, 100);

      final second = store.redeem(store.rewards.first);
      expect(second.status, RedeemStatus.insufficientPoints);
      expect(store.points, 100);
      expect(store.rewards.first.stock, 9);
    });
  });

  group('levelFor', () {
    test('batas level sesuai aturan', () {
      expect(AppStore.levelFor(0), 'Pemula');
      expect(AppStore.levelFor(499), 'Pemula');
      expect(AppStore.levelFor(500), 'Penjaga Bumi');
      expect(AppStore.levelFor(1000), 'Eco Warrior');
    });
  });
}
