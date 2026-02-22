import 'package:flutter/material.dart';

/// Reusable full-page background for Kelola Relasi and Permintaan pages.
/// Matches Figma node 2358-2751:
///   - Base gradient: page/primary  #F8FAFC (0%) → #DBEAFE (100%), top→bottom
///   - Vector 3 (2358-2753): sky/400 #00BCFF, wavy left-fill shape
///   - Vector  (2358-2752): sky/300 #74D4FF, lower-left blob at (-65, 272) 475×658
class RelationshipBackground extends StatelessWidget {
  final Widget child;

  const RelationshipBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Layer 1 — page/primary linear gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF8FAFC), Color(0xFFDBEAFE)],
            ),
          ),
        ),
        // Layer 2 — sky/400 wavy shape (Vector 3, node 2358-2753)
        CustomPaint(painter: _WavePainter()),
        // Layer 3 — sky/300 lower-left blob (Vector, node 2358-2752)
        CustomPaint(painter: _BlobPainter()),
        // Page content
        child,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// sky/400 (#00BCFF) — wavy left-fill shape matching Vector 3 (2358-2753)
// Covers the left portion of the screen with a wavy right boundary.
// ---------------------------------------------------------------------------
class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00BCFF).withOpacity(0.13)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = Path();
    // Start top-left
    path.moveTo(0, 0);
    // Top edge reaches 75% of width
    path.lineTo(w * 0.75, 0);

    // ── Wavy right boundary, traced from Figma node 2358-2753 ──────────────
    // First bulge right (y ≈ 11%)
    path.cubicTo(
      w * 0.88, h * 0.02,
      w * 0.93, h * 0.07,
      w * 0.86, h * 0.115,
    );
    // Dip left (y ≈ 27%)
    path.cubicTo(
      w * 0.79, h * 0.145,
      w * 0.63, h * 0.21,
      w * 0.53, h * 0.27,
    );
    // Second bulge right (y ≈ 42%)
    path.cubicTo(
      w * 0.43, h * 0.32,
      w * 0.52, h * 0.38,
      w * 0.57, h * 0.42,
    );
    // Dip left (y ≈ 55%)
    path.cubicTo(
      w * 0.62, h * 0.46,
      w * 0.46, h * 0.51,
      w * 0.33, h * 0.55,
    );
    // Sweep to bottom at 47% width
    path.cubicTo(
      w * 0.20, h * 0.59,
      w * 0.36, h * 0.86,
      w * 0.47, h,
    );

    path.lineTo(0, h);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// sky/300 (#74D4FF) — lower-left blob matching Vector (2358-2752)
// Figma position: x=-65, y=272 in a 360×800 frame; size 475×658.
// Normalised to [0,1]×[0,1]:
//   left = -65/360 = -0.181   top  = 272/800 = 0.340
//   right= 410/360 =  1.139   btm  = 930/800 = 1.163
// The visible top boundary is a smooth convex-upward curve.
// ---------------------------------------------------------------------------
class _BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF74D4FF).withOpacity(0.20)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = Path();
    // Begin at off-screen right at y=34% (top-right of blob within page)
    path.moveTo(w * 1.14, h * 0.34);
    // Smooth top boundary arching up then back down toward off-screen left
    path.cubicTo(
      w * 0.88, h * 0.23, // ctrl 1 — right-center, slightly above
      w * 0.44, h * 0.23, // ctrl 2 — center, same height
      -w * 0.18, h * 0.41, // end: off left, slightly below start
    );
    // Fill the entire bottom (both sides extend off-screen)
    path.lineTo(-w * 0.18, h * 1.16);
    path.lineTo(w * 1.14, h * 1.16);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
