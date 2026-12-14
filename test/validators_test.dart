import 'package:flutter_test/flutter_test.dart';
import 'package:go_green/utils/validators.dart';

void main() {
  group('Validators.activityDescription', () {
    test('menolak kosong dan spasi', () {
      expect(Validators.activityDescription(''), isNotNull);
      expect(Validators.activityDescription('   '), isNotNull);
      expect(Validators.activityDescription(null), isNotNull);
    });

    test('menolak kurang dari batas minimal', () {
      expect(Validators.activityDescription('pendek'), isNotNull);
    });

    test('menerima deskripsi valid', () {
      expect(
        Validators.activityDescription('Kumpulkan botol plastik di rumah'),
        isNull,
      );
    });

    test('menolak lebih dari 200 karakter', () {
      expect(Validators.activityDescription('a' * 201), isNotNull);
      expect(Validators.activityDescription('a' * 200), isNull);
    });
  });

  group('Validators.email', () {
    test('format email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('bukan-email'), isNotNull);
      expect(Validators.email('user@example.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('minimal 6 karakter', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });
}
