import 'dart:io';

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Displays either a bundled sample asset or a local file path without stretching.
class AppSessionImage extends StatelessWidget {
  const AppSessionImage({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.mdAll,
  });

  final String imagePath;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isAsset = imagePath.startsWith('assets/');

    return ClipRRect(
      borderRadius: borderRadius,
      child: isAsset
          ? Image.asset(
              imagePath,
              fit: fit,
              errorBuilder: (_, _, _) => _buildFallback(palette),
            )
          : Image.file(
              File(imagePath),
              fit: fit,
              errorBuilder: (_, _, _) => _buildFallback(palette),
            ),
    );
  }

  Widget _buildFallback(HairTrackPalette palette) {
    return Container(
      color: palette.surfaceMuted,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        color: palette.textTertiary,
        size: 28,
      ),
    );
  }
}
