import 'package:flutter/material.dart';

import '../theme.dart';

/// Pemetaan data (kategori / emoji bawaan data) → ikon Material.
/// Emoji di DummyData hanya dipakai sebagai kunci fallback, tidak ditampilkan.
class AppIcons {
  AppIcons._();

  static IconData category(String category) => switch (category) {
    'Plastik' => Icons.recycling_rounded,
    'Organik' => Icons.eco_rounded,
    'Kertas' => Icons.inventory_2_rounded,
    'Elektronik' => Icons.electrical_services_rounded,
    'Logam' => Icons.hardware_rounded,
    _ => Icons.delete_outline_rounded,
  };

  static Color categoryColor(String category) => switch (category) {
    'Plastik' => const Color(0xFF1E88E5),
    'Organik' => AppColors.primary,
    'Kertas' => const Color(0xFFEF6C00),
    'Elektronik' => const Color(0xFF5C6BC0),
    'Logam' => const Color(0xFF78909C),
    _ => AppColors.textSecondary,
  };

  static IconData reward(String emoji) => switch (emoji) {
    '🎁' => Icons.card_giftcard_rounded,
    '🥤' => Icons.local_drink_rounded,
    '👜' => Icons.shopping_bag_rounded,
    '🌳' => Icons.park_rounded,
    '🛒' => Icons.shopping_cart_rounded,
    '🥢' => Icons.restaurant_rounded,
    _ => Icons.redeem_rounded,
  };

  static IconData article(String emoji) {
    if (emoji.contains('🗑')) return Icons.delete_outline_rounded;
    return switch (emoji) {
      '🌱' => Icons.eco_rounded,
      '🌊' => Icons.water_rounded,
      '💚' => Icons.favorite_rounded,
      _ => Icons.menu_book_rounded,
    };
  }
}
