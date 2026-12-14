/// Hasil percobaan penukaran reward.
enum RedeemStatus {
  success,
  insufficientPoints,
  outOfStock,
  notFound,
}

class RedeemResult {
  const RedeemResult({
    required this.status,
    required this.pointsLeft,
    this.rewardTitle,
  });

  final RedeemStatus status;
  final int pointsLeft;
  final String? rewardTitle;

  bool get isSuccess => status == RedeemStatus.success;

  String get message {
    switch (status) {
      case RedeemStatus.success:
        return 'Reward berhasil ditukar! 🎉';
      case RedeemStatus.insufficientPoints:
        return 'Poin tidak cukup untuk menukar reward ini.';
      case RedeemStatus.outOfStock:
        return 'Stok reward sudah habis.';
      case RedeemStatus.notFound:
        return 'Reward tidak ditemukan.';
    }
  }
}
