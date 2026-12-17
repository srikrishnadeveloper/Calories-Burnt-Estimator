import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HealthColors {
  static const paper = Color(0xFFF3F6EF);
  static const panel = Color(0xFFFFFFFF);
  static const ink = Color(0xFF14211F);
  static const pine = Color(0xFF173D36);
  static const track = Color(0xFF19735C);
  static const pulse = Color(0xFF8ABD45);
  static const ember = Color(0xFFD85E42);
  static const cyan = Color(0xFF2A8DA3);
  static const line = Color(0xFFD8E0D3);
  static const muted = Color(0xFF64736D);
  static const faint = Color(0xFFE5EBDD);
}

Widget healthPanel({
  required Widget child,
  EdgeInsetsGeometry padding = const EdgeInsets.all(18),
  Color? color,
  Color? borderColor,
}) {
  return Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? HealthColors.panel,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: borderColor ?? HealthColors.line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x11000000),
          blurRadius: 14,
          offset: Offset(0, 7),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(19),
      child: child,
    ),
  );
}

Widget healthEyebrow(String text, [Color color = HealthColors.track]) {
  final label = text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  return Padding(
    padding: const EdgeInsets.only(left: 2),
    child: Text(
      label,
      style: GoogleFonts.inter(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.05,
      ),
    ),
  );
}

Widget healthProofChip(String label, [Color color = HealthColors.track]) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(0.10),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withOpacity(0.24)),
    ),
    child: Text(
      label,
      style: GoogleFonts.inter(
        color: color,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
