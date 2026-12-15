import 'package:flutter/material.dart';

class NexoraColors {
  NexoraColors._();

  static const Color primaryBackground = Color(0xFF080A0D);
  static const Color secondaryBackground = Color(0xFF11151B);
  static const Color cardBackground = Color(0xFF171D25);
  static const Color primaryAccent = Color(0xFFB6FF3B);
  static const Color secondaryAccent = Color(0xFF9146FF);
  static const Color primaryText = Color(0xFFFFFFFF);
  static const Color secondaryText = Color(0xFFA0A8B4);
  static const Color border = Color(0xFF292F39);
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  static List<BoxShadow> subtleNeonGlow({Color color = primaryAccent}) => [
        BoxShadow(
          color: color.withValues(alpha: 0.16),
          blurRadius: 18,
          spreadRadius: 0,
          offset: const Offset(0, 4),
        ),
      ];
}
