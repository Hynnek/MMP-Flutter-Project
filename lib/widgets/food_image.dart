import 'package:bungkus_lagi/theme/app_theme.dart';
import 'package:flutter/material.dart';

class FoodImage extends StatelessWidget {
  final String imageUrl;
  final String category;
  final double? width;
  final double? height;
  final BoxFit fit;

  const FoodImage({
    super.key,
    required this.imageUrl,
    required this.category,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) {
      return _buildFallback();
    }

    return Image.network(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _buildFallback(),
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Stack(
          fit: StackFit.expand,
          children: [
            _buildFallback(),
            const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.primaryGreen,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFallback() {
    final (icon, start, end) = switch (category) {
      'Roti & Kue' => (
        Icons.bakery_dining_rounded,
        const Color(0xFFFFF3E0),
        const Color(0xFFFFE0B2),
      ),
      'Buah & Sayur' => (
        Icons.eco_rounded,
        const Color(0xFFE8F5E9),
        const Color(0xFFC8E6C9),
      ),
      'Minuman' => (
        Icons.local_cafe_rounded,
        const Color(0xFFEFEBE9),
        const Color(0xFFD7CCC8),
      ),
      _ => (
        Icons.restaurant_rounded,
        const Color(0xFFE8F5E9),
        const Color(0xFFDCEFD8),
      ),
    };

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [start, end],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 48,
          color: AppColors.primaryGreen.withValues(alpha: 0.65),
        ),
      ),
    );
  }
}
