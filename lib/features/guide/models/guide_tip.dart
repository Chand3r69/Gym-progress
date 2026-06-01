import 'package:flutter/material.dart';

class GuideTip {
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String category;

  const GuideTip({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.category,
  });
}
