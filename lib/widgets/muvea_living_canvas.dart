import 'package:flutter/material.dart';
import '../theme/muvea_theme.dart';

/// Living Canvas background matching the blush-ivory silk & deep wine reference:
/// concentric soft cream arches, hanging 4-point champagne sparkle, flowing S-curves,
/// and a deep burgundy silk wave in the bottom-right corner.
class MuveaLivingCanvas extends StatelessWidget {
  final Widget child;
  final double scrollOffset;

  const MuveaLivingCanvas({
    super.key,
    required this.child,
    this.scrollOffset = 0,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final effectiveOffset = reduceMotion ? 0.0 : scrollOffset;

    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: MuveaTheme.warmIvory),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _LivingCanvasPainter(scrollOffset: effectiveOffset),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _LivingCanvasPainter extends CustomPainter {
  final double scrollOffset;

  const _LivingCanvasPainter({required this.scrollOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p1 = (scrollOffset * 0.07).clamp(0.0, 90.0);
    final p2 = (scrollOffset * 0.12).clamp(0.0, 140.0);

    // Top soft ivory concentric arch wash
    final archFill = Paint()
      ..color = MuveaTheme.warmIvorySoft.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    final topArch = Path()
      ..moveTo(w * 0.34, 0)
      ..quadraticBezierTo(w * 0.38, h * 0.25 - p1 * 0.4, w, h * 0.22 - p1 * 0.3)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(topArch, archFill);

    // Fine concentric arch outline
    final archStroke = Paint()
      ..color = MuveaTheme.blush.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    final innerArch = Path()
      ..moveTo(w * 0.44, 0)
      ..quadraticBezierTo(w * 0.48, h * 0.18 - p1 * 0.3, w, h * 0.15 - p1 * 0.2);
    canvas.drawPath(innerArch, archStroke);

    // Hanging vertical champagne hairline + 4-point star sparkle
    final starX = w * 0.56;
    final starY = 58.0 - p1 * 0.15;
    final linePaint = Paint()
      ..color = MuveaTheme.mutedChampagne.withValues(alpha: 0.55)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(starX, 0), Offset(starX, starY), linePaint);

    final starPaint = Paint()
      ..color = MuveaTheme.mutedChampagne.withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;
    final star = Path()
      ..moveTo(starX, starY - 14)
      ..quadraticBezierTo(starX + 2, starY - 2, starX + 14, starY)
      ..quadraticBezierTo(starX + 2, starY + 2, starX, starY + 14)
      ..quadraticBezierTo(starX - 2, starY + 2, starX - 14, starY)
      ..quadraticBezierTo(starX - 2, starY - 2, starX, starY - 14)
      ..close();
    canvas.drawPath(star, starPaint);

    // Flowing mid S-curve blush silk band
    final bandPaint = Paint()
      ..color = MuveaTheme.softBeige.withValues(alpha: 0.48)
      ..style = PaintingStyle.fill;
    final midBand = Path()
      ..moveTo(0, h * 0.36 - p2 * 0.2)
      ..cubicTo(w * 0.32, h * 0.48 - p1 * 0.2, w * 0.65, h * 0.28 - p2 * 0.15, w, h * 0.34)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(midBand, bandPaint);

    // Bottom-right deep wine burgundy silk wave framing floating pill nav
    final winePaint = Paint()
      ..color = MuveaTheme.deepBurgundy
      ..style = PaintingStyle.fill;
    final wineWave = Path()
      ..moveTo(w * 0.62, h)
      ..quadraticBezierTo(w * 0.80, h * 0.94, w, h * 0.86)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(wineWave, winePaint);
  }

  @override
  bool shouldRepaint(covariant _LivingCanvasPainter oldDelegate) {
    return (oldDelegate.scrollOffset - scrollOffset).abs() > 0.5;
  }
}
