import 'package:flutter/material.dart';

/// Standard scalp angles supported for weekly photo tracking and comparison.
enum PhotoCategory {
  crown('Crown', Icons.adjust_rounded),
  front('Front', Icons.face_retouching_natural_rounded),
  left('Left', Icons.turn_left_rounded),
  right('Right', Icons.turn_right_rounded);

  const PhotoCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}
