import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Shared background for all Profile screens.
/// Matches Figma "Informasi Profil- Background" (node 2363-2891)
/// from file FjE9QSf4ziUTJ5WVgMccqT.
///
/// Layers:
///  1. page/primary gradient (#F8FAFC → #DBEAFE, 155.77°)
///  2. Subtle white wave (Vector 4)
///  3. Seven coloured blurred bubble ellipses
class ProfileBackground extends StatelessWidget {
  final Widget child;

  const ProfileBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Layer 1 — page/primary gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-0.45, -0.90),
              end: Alignment(0.45, 0.90),
              colors: [Color(0xFFF8FAFC), Color(0xFFDBEAFE)],
            ),
          ),
        ),
        // Layer 2 — subtle white wave (Figma Vector 4)
        CustomPaint(painter: _WavePainter()),
        // Layer 3 — 7 blurred bubble ellipses
        CustomPaint(painter: _BubblePainter()),
        // Page content
        child,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Wave — Figma Vector 4 (node 2363:2895)
// Position: (0, 171), Size: 359×547. Very subtle white overlay covering
// the lower ~68% of the frame.
// ---------------------------------------------------------------------------
class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final path = Path();
    // Wave starts at ~21% from top (171/800)
    final waveY = h * 0.214;

    path.moveTo(0, waveY + h * 0.06);
    path.cubicTo(
      w * 0.15,
      waveY,
      w * 0.40,
      waveY + h * 0.04,
      w * 0.60,
      waveY + h * 0.02,
    );
    path.cubicTo(
      w * 0.80,
      waveY,
      w * 0.95,
      waveY + h * 0.03,
      w,
      waveY + h * 0.01,
    );

    // Fill down to bottom
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Bubbles — 7 Figma Ellipse nodes (2363:2930 – 2363:2936)
// All positions are relative to the 360×800 design frame and scaled
// proportionally to the actual canvas size.
//
// Each bubble is drawn with a MaskFilter blur to reproduce the soft
// frosted-circle effect from Figma's layer blur.
// ---------------------------------------------------------------------------
class _BubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Scale factors relative to the Figma design frame (360 × 800)
    final sx = w / 360;
    final sy = h / 800;

    final bubbles = <_Bubble>[
      // ── Ellipse 7 (2363:2930) ─────────────────────────────────────
      // Light blue · top-left area
      // Figma rect: (70, -11)  75×74  →  center (107.5, 26)
      _Bubble(
        cx: 107.5 * sx,
        cy: 26 * sy,
        radius: 37 * sx,
        sigma: 18 * sx,
        color: const Color(0xFF93C5FD), // blue-300
        opacity: 0.55,
      ),

      // ── Ellipse 9 (2363:2935) ─────────────────────────────────────
      // Purple / violet
      // Figma rect: (121, 37)  35×35  →  center (138.5, 54.5)
      _Bubble(
        cx: 138.5 * sx,
        cy: 54.5 * sy,
        radius: 17.5 * sx,
        sigma: 10 * sx,
        color: const Color(0xFFC4B5FD), // violet-300
        opacity: 0.50,
      ),

      // ── Ellipse 11 (2363:2933) ────────────────────────────────────
      // Pink / salmon · top-right
      // Figma rect: (284, 10)  52×51  →  center (310, 35.5)
      _Bubble(
        cx: 310 * sx,
        cy: 35.5 * sy,
        radius: 26 * sx,
        sigma: 14 * sx,
        color: const Color(0xFFFCA5A5), // red-300
        opacity: 0.45,
      ),

      // ── Ellipse 10 (2363:2931) ────────────────────────────────────
      // Yellow / cream · far right (partially off-screen)
      // Figma rect: (345, 87)  49×48  →  center (369.5, 111)
      _Bubble(
        cx: 369.5 * sx,
        cy: 111 * sy,
        radius: 24.5 * sx,
        sigma: 12 * sx,
        color: const Color(0xFFFDE68A), // amber-200
        opacity: 0.50,
      ),

      // ── Ellipse 12 (2363:2934) ────────────────────────────────────
      // Lime green · left side
      // Figma rect: (53, 122)  25×25  →  center (65.5, 134.5)
      _Bubble(
        cx: 65.5 * sx,
        cy: 134.5 * sy,
        radius: 12.5 * sx,
        sigma: 8 * sx,
        color: const Color(0xFFBEF264), // lime-300
        opacity: 0.50,
      ),

      // ── Ellipse 13 (2363:2932) ────────────────────────────────────
      // Pale blue / lavender · right edge (partially off-screen)
      // Figma rect: (353, 162)  65×65  →  center (385.5, 194.5)
      _Bubble(
        cx: 385.5 * sx,
        cy: 194.5 * sy,
        radius: 32.5 * sx,
        sigma: 18 * sx,
        color: const Color(0xFFBFDBFE), // blue-200
        opacity: 0.55,
      ),

      // ── Ellipse 14 (2363:2936) ────────────────────────────────────
      // Orange / peach · left area
      // Figma rect: (79, 193)  21×21  →  center (89.5, 203.5)
      _Bubble(
        cx: 89.5 * sx,
        cy: 203.5 * sy,
        radius: 10.5 * sx,
        sigma: 7 * sx,
        color: const Color(0xFFFDBA74), // orange-300
        opacity: 0.55,
      ),
    ];

    for (final b in bubbles) {
      final paint = Paint()
        ..color = b.color.withValues(alpha: b.opacity)
        ..style = PaintingStyle.fill
        ..maskFilter = ui.MaskFilter.blur(BlurStyle.normal, b.sigma);

      canvas.drawCircle(Offset(b.cx, b.cy), b.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Bubble {
  final double cx;
  final double cy;
  final double radius;
  final double sigma;
  final double opacity;
  final Color color;

  const _Bubble({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.sigma,
    required this.opacity,
    required this.color,
  });
}
