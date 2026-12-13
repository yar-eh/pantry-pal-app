import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/theme/pantry_theme.dart';

class FoodPhotoThumbnail extends StatelessWidget {
  const FoodPhotoThumbnail({
    super.key,
    required this.photoPath,
    required this.fallbackIcon,
    this.size = 56,
    this.borderRadius = 14,
  });

  final String? photoPath;
  final IconData fallbackIcon;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final trimmed = photoPath?.trim();
    final file = (trimmed != null && trimmed.isNotEmpty) ? File(trimmed) : null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: PantryTheme.sageLight,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: PantryTheme.borderTone),
      ),
      clipBehavior: Clip.antiAlias,
      child: file != null && file.existsSync()
          ? Image.file(
              file,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _FallbackIcon(icon: fallbackIcon),
            )
          : _FallbackIcon(icon: fallbackIcon),
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(child: Icon(icon, color: PantryTheme.sagePrimary, size: 24));
  }
}
