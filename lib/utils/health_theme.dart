import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HealthColors {
  static const paper = Color(0xFFF2EEE2);
  static const panel = Color(0xFFFBF8EF);
  static const ink = Color(0xFF17242B);
  static const pine = Color(0xFF183D35);
  static const track = Color(0xFF2F6B3F);
  static const pulse = Color(0xFFB9E33F);
  static const ember = Color(0xFFE65E3F);
  static const cyan = Color(0xFF2A9AA5);
  static const line = Color(0xFFD5CEBC);
  static const muted = Color(0xFF68736F);
  static const faint = Color(0xFFE7E0CF);
}

class PulseTape extends StatelessWidget {
  const PulseTape({
    super.key,
    this.height = 74,
    this.color = HealthColors.track,
    this.opacity = 0.18,
  });

  final double height;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _PulseTapePainter(color: color.withOpacity(opacity)),
      ),
    );
  }
}

class _PulseTapePainter extends CustomPainter {
  const _PulseTapePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = color.withOpacity(0.32)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 8.0; y < size.height; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final pulsePaint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final baseline = size.height * 0.58;
    final beat = math.max(120.0, size.width / 5);
    final path = Path()..moveTo(0, baseline);
    for (var x = 0.0; x <= size.width + beat; x += beat) {
      path
        ..lineTo(x + beat * 0.17, baseline)
        ..lineTo(x + beat * 0.23, baseline - size.height * 0.13)
        ..lineTo(x + beat * 0.29, baseline + size.height * 0.15)
        ..lineTo(x + beat * 0.35, baseline - size.height * 0.42)
        ..lineTo(x + beat * 0.42, baseline + size.height * 0.25)
        ..lineTo(x + beat * 0.49, baseline)
        ..cubicTo(
          x + beat * 0.62,
          baseline - size.height * 0.13,
          x + beat * 0.73,
          baseline - size.height * 0.13,
          x + beat * 0.86,
          baseline,
        );
    }
    canvas.drawPath(path, pulsePaint);

    final dotPaint = Paint()..color = color.withOpacity(0.72);
    for (var x = beat * 0.35; x < size.width; x += beat) {
      canvas.drawCircle(Offset(x, baseline - size.height * 0.42), 3.4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PulseTapePainter oldDelegate) =>
      oldDelegate.color != color;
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
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: borderColor ?? HealthColors.line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x11000000),
          blurRadius: 22,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: child,
    ),
  );
}

Widget healthEyebrow(String text, [Color color = HealthColors.track]) {
  return Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Text(
      '\u2007${text.toUpperCase()}',
      style: GoogleFonts.ibmPlexMono(
        color: color,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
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
      style: GoogleFonts.ibmPlexMono(
        color: color,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
