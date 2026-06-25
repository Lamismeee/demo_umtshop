import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class ProductArtwork extends StatelessWidget {
  const ProductArtwork({
    super.key,
    required this.label,
    this.size = 92,
    this.borderRadius = 14,
  });

  final String label;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final icon = switch (label) {
      'duck' => Icons.toys_rounded,
      'tote' => Icons.shopping_bag_rounded,
      'backpack' => Icons.backpack_rounded,
      'shirt' => Icons.checkroom_rounded,
      'polo' => Icons.dry_cleaning_rounded,
      'pants' => Icons.straighten_rounded,
      _ => Icons.image_outlined,
    };

    final colors = switch (label) {
      'duck' => const [Color(0xFFFDFDFD), Color(0xFFE9EEF7)],
      'tote' => const [Color(0xFFDFF2F1), Color(0xFFF7F9FF)],
      'backpack' => const [Color(0xFFE5ECFF), Color(0xFFF7F9FF)],
      'shirt' => const [Color(0xFFF4F1EC), Color(0xFFFDFDFD)],
      'polo' => const [Color(0xFFF0F3FF), Color(0xFFFDFDFD)],
      'pants' => const [Color(0xFFE5ECFF), Color(0xFFF5F6FB)],
      _ => const [Color(0xFFF2F2F2), Color(0xFFFAFAFA)],
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          icon,
          size: size * 0.52,
          color: AppTheme.primary,
        ),
      ),
    );
  }
}
