import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'nexora_colors.dart';

class NexoraTypography {
  NexoraTypography._();

  static TextStyle displayLarge({Color color = NexoraColors.primaryText}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: color,
      );

  static TextStyle headingMedium({Color color = NexoraColors.primaryText}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: color,
      );

  static TextStyle titleSmall({Color color = NexoraColors.primaryText}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle promoHeading({Color color = NexoraColors.primaryAccent}) =>
      GoogleFonts.sora(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: color,
      );

  static TextStyle bodyMedium({Color color = NexoraColors.primaryText}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color,
      );

  static TextStyle bodyMuted() => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: NexoraColors.secondaryText,
      );

  static TextTheme buildTextTheme() {
    return GoogleFonts.interTextTheme().copyWith(
      displayLarge: displayLarge(),
      headlineMedium: headingMedium(),
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: NexoraColors.primaryText,
      ),
      titleMedium: titleSmall(),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        color: NexoraColors.primaryText,
      ),
      bodyMedium: bodyMedium(),
      bodySmall: bodyMuted(),
      labelLarge: GoogleFonts.spaceGrotesk(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: NexoraColors.primaryBackground,
      ),
    );
  }
}
