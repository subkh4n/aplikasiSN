import 'package:flutter/material.dart';
import '../../core/constants.dart';

/// Background dekoratif dengan siluet masjid khas Islami dan palet warna selaras MAIN (Dark & Gold Amber)
class MosqueHeaderBackground extends StatelessWidget {
  final Widget child;

  const MosqueHeaderBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.backgroundDark,
            AppColors.backgroundMid,
            AppColors.backgroundWarm,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _MosqueSilhouettePainter(),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _MosqueSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final path = Path();
    final h = size.height;
    final w = size.width;

    // Base horizon line for the silhouette
    final baseH = h * 0.95;

    path.moveTo(0, h);
    path.lineTo(0, baseH);

    // Left Minaret
    path.lineTo(w * 0.06, baseH);
    path.lineTo(w * 0.06, h * 0.50);
    // Minaret balcony & spire
    path.lineTo(w * 0.05, h * 0.50);
    path.lineTo(w * 0.07, h * 0.40);
    path.lineTo(w * 0.09, h * 0.50);
    path.lineTo(w * 0.08, h * 0.50);
    path.lineTo(w * 0.08, baseH);

    // Left small dome
    path.lineTo(w * 0.18, baseH);
    path.quadraticBezierTo(w * 0.25, h * 0.65, w * 0.32, baseH);

    // Center Large Dome
    path.lineTo(w * 0.35, baseH);
    path.cubicTo(
      w * 0.38, h * 0.52,
      w * 0.46, h * 0.45,
      w * 0.50, h * 0.42,
    );
    path.cubicTo(
      w * 0.54, h * 0.45,
      w * 0.62, h * 0.52,
      w * 0.65, baseH,
    );

    // Right small dome
    path.lineTo(w * 0.68, baseH);
    path.quadraticBezierTo(w * 0.75, h * 0.65, w * 0.82, baseH);

    // Right Minaret
    path.lineTo(w * 0.88, baseH);
    path.lineTo(w * 0.88, h * 0.48);
    path.lineTo(w * 0.87, h * 0.48);
    path.lineTo(w * 0.89, h * 0.38);
    path.lineTo(w * 0.91, h * 0.48);
    path.lineTo(w * 0.90, h * 0.48);
    path.lineTo(w * 0.90, baseH);

    path.lineTo(w, baseH);
    path.lineTo(w, h);
    path.close();

    canvas.drawPath(path, paint);

    // Draw second subtle foreground layer
    final paintFront = Paint()
      ..color = AppColors.backgroundDark.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    final pathFront = Path();
    pathFront.moveTo(0, h);
    pathFront.lineTo(0, h * 0.92);
    pathFront.quadraticBezierTo(w * 0.15, h * 0.82, w * 0.35, h * 0.92);
    pathFront.quadraticBezierTo(w * 0.65, h * 0.78, w * 0.85, h * 0.93);
    pathFront.lineTo(w, h * 0.92);
    pathFront.lineTo(w, h);
    pathFront.close();

    canvas.drawPath(pathFront, paintFront);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
