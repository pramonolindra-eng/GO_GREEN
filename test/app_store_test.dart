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

  group('levelFor', () {
    test('batas level sesuai aturan', () {
      expect(AppStore.levelFor(0), 'Pemula');
      expect(AppStore.levelFor(499), 'Pemula');
      expect(AppStore.levelFor(500), 'Penjaga Bumi');
      expect(AppStore.levelFor(1000), 'Eco Warrior');
    });
  });
}
