class DummyData {
  static const String userName = 'Fernando Kinansyah';
  static const String userEmail = 'rawr@gmail.com';
  static const int userPoints = 1250;
  static const String userLevel = 'Eco Warrior';
  static const int totalActivities = 24;
  static const int totalWeightKg = 18;

  static final List<Map<String, dynamic>> activities = [
    {
      'id': '1',
      'category': 'Plastik',
      'points': 20,
      'status': 'verified',
      'date': '10 Sep 2026',
      'description': 'Kumpulkan botol plastik di sekitar rumah',
      'icon': '♻️',
    },
    {
      'id': '2',
      'category': 'Organik',
      'points': 10,
      'status': 'verified',
      'date': '08 Sep 2026',
      'description': 'Kompos sampah dapur',
      'icon': '🍃',
    },
    {
      'id': '3',
      'category': 'Elektronik',
      'points': 30,
      'status': 'pending',
      'date': '07 Sep 2026',
      'description': 'Serahkan charger rusak ke dropbox',
      'icon': '🔌',
    },
    {
      'id': '4',
      'category': 'Kertas',
      'points': 15,
      'status': 'verified',
      'date': '05 Sep 2026',
      'description': 'Kumpulkan kardus bekas',
      'icon': '📦',
    },
    {
      'id': '5',
      'category': 'Plastik',
      'points': 20,
      'status': 'rejected',
      'date': '03 Sep 2026',
      'description': 'Foto kurang jelas',
      'icon': '❌',
    },
  ];

  static final List<Map<String, dynamic>> rewards = [
    {
      'id': '1',
      'title': 'Voucher GoPay 20K',
      'points': 500,
      'stock': 50,
      'image': '🎁',
      'description': 'Voucher saldo GoPay senilai Rp20.000',
    },
    {
      'id': '2',
      'title': 'Tumbler Eco',
      'points': 800,
      'stock': 20,
      'image': '🥤',
      'description': 'Tumbler stainless ramah lingkungan 500ml',
    },
    {
      'id': '3',
      'title': 'Tote Bag Kanvas',
      'points': 400,
      'stock': 100,
      'image': '👜',
      'description': 'Tote bag kanvas reusable',
    },
    {
      'id': '4',
      'title': 'Pohon Mangga',
      'points': 300,
      'stock': 200,
      'image': '🌳',
      'description': 'Donasi 1 bibit pohon mangga',
    },
    {
      'id': '5',
      'title': 'Voucher Alfamart 50K',
      'points': 1200,
      'stock': 30,
      'image': '🛒',
      'description': 'Voucher belanja Alfamart Rp50.000',
    },
    {
      'id': '6',
      'title': 'Sedotan Stainless',
      'points': 250,
      'stock': 75,
      'image': '🥢',
      'description': 'Set sedotan stainless + pouch',
    },
  ];

  static final List<Map<String, dynamic>> articles = [
    {
      'id': '1',
      'title': 'Cara Memilah Sampah Rumah Tangga',
      'category': 'Panduan',
      'readTime': '5 menit',
      'image': '🗑️',
      'content':
          'Memilah sampah adalah langkah pertama untuk hidup ramah lingkungan.\n\n'
              '1. Pisahkan sampah organik dan anorganik.\n'
              '2. Sampah organik: sisa makanan, daun, sayur.\n'
              '3. Sampah anorganik: plastik, kertas, logam, kaca.\n'
              '4. Sampah B3 (bahan berbahaya): baterai, lampu, obat.\n\n'
              'Dengan memilah sampah, kita membantu proses daur ulang menjadi lebih efisien.',
    },
    {
      'id': '2',
      'title': 'Manfaat Kompos untuk Tanaman',
      'category': 'Tips',
      'readTime': '4 menit',
      'image': '🌱',
      'content': 'Kompos adalah pupuk organik hasil penguraian sampah organik.\n\n'
          'Manfaat kompos:\n'
          '- Menyuburkan tanah\n'
          '- Mengurangi sampah TPA\n'
          '- Ramah lingkungan\n\n'
          'Cara membuat kompos sederhana: siapkan wadah, masukkan sampah organik, aduk tiap 3 hari, dan tunggu 4-6 minggu.',
    },
    {
      'id': '3',
      'title': 'Bahaya Sampah Plastik bagi Laut',
      'category': 'Edukasi',
      'readTime': '7 menit',
      'image': '🌊',
      'content': 'Setiap tahun, 8 juta ton plastik berakhir di laut.\n\n'
          'Dampaknya:\n'
          '- Hewan laut mati karena menelan plastik\n'
          '- Mikroplastik masuk ke rantai makanan\n'
          '- Ekosistem laut rusak\n\n'
          'Solusi: kurangi plastik sekali pakai, gunakan tas kain, dan daur ulang.',
    },
    {
      'id': '4',
      'title': '5 Kebiasaan Ramah Lingkungan Sehari-hari',
      'category': 'Tips',
      'readTime': '3 menit',
      'image': '💚',
      'content': '1. Bawa tumbler sendiri\n'
          '2. Gunakan tas kain\n'
          '3. Matikan lampu saat tidak dipakai\n'
          '4. Hemat air\n'
          '5. Pilah sampah\n\n'
          'Mulai dari hal kecil, dampaknya besar untuk bumi!',
    },
  ];
}
