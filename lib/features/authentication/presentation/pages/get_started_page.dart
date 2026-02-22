import 'package:flutter/material.dart';
import 'package:temanmu/core/themes/temanmu_colors.dart';
import 'package:temanmu/services/router_service.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFFDFF2FE), // sky/100
        ),
        child: Stack(
          children: [
            // Background decorative shapes
            _buildBackgroundDecorations(screenSize),
            
            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo and App Name
                  _buildLogoSection(),
                ],
              ),
            ),
            
            // Bottom buttons - positioned at the bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildButtonsSection(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundDecorations(Size screenSize) {
    return Stack(
      children: [
        // Vector 3 (node 2358-2828): sky/400 wavy left-fill shape
        Positioned.fill(
          child: CustomPaint(painter: _GsWavePainter()),
        ),
        // Vector (node 2358-2829): sky/400 lower-left diagonal blob
        Positioned.fill(
          child: CustomPaint(painter: _GsBlobPainter()),
        ),
        // Ellipse 5 (node 2358-2830): soft sky/400 glow at top-right
        Positioned(
          top: -50,
          right: -50,
          child: Container(
            width: 280,
            height: 275,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.75,
                colors: [
                  const Color(0xFF00BCFF).withOpacity(0.28),
                  const Color(0xFF00BCFF).withOpacity(0.10),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoSection() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Logo
        Container(
          width: 147,
          height: 147,
          decoration: BoxDecoration(
            color: TemanmuColors.primary,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: TemanmuColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Image.asset(
              'assets/logo-white.png',
              width: 110,
              height: 110,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback if logo.png doesn't exist - show icon
                return const Icon(
                  Icons.favorite,
                  size: 80,
                  color: Colors.white,
                );
              },
            ),
          ),
        ),
        
        const SizedBox(height: 15),
        
        // App name
        const Text(
          'TemanMu',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 44,
            fontWeight: FontWeight.bold,
            color: Color(0xFF101828), // gray/900
            height: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildButtonsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
      child: Row(
        children: [
          // Sign In Button - starts from left edge
          Expanded(
            flex: 1,
            child: _SignInButton(
              onPressed: () => router.go('/login'),
            ),
          ),
          
          // Sign Up Button - ends at right edge  
          Expanded(
            flex: 1,
            child: _SignUpButton(
              onPressed: () => router.go('/register'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  
  const _SignInButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 86,
        decoration: BoxDecoration(
          color: TemanmuColors.primary,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Inner shadow effect
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.15),
                    Colors.transparent,
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.3, 1.0],
                ),
              ),
            ),
            // Text
            const Center(
              child: Text(
                'Sign In',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignUpButton extends StatelessWidget {
  final VoidCallback onPressed;
  
  const _SignUpButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 94,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Inner shadow effect
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    Colors.transparent,
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.25, 1.0],
                ),
              ),
            ),
            // Text
            const Center(
              child: Text(
                'Sign Up',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: TemanmuColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Matches Figma Vector 3 (node 2358-2828): x=0, y=0, w=304, h=820
// sky/400 wavy left-fill shape with 2 S-curve indentations on the right boundary.
class _GsWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00BCFF).withOpacity(0.30)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(0, 0);
    // Top edge: 304/360 ≈ 84% of frame width
    path.lineTo(w * 0.844, 0);

    // ── Right boundary traced from Figma node 2358-2828 ────────────────────
    // First dip: top (84%) → indent (41%) at y≈22%
    path.cubicTo(
      w * 0.844, h * 0.06,
      w * 0.65,  h * 0.14,
      w * 0.41,  h * 0.22,
    );
    // Back right: indent → wide (56%) at y≈36%
    path.cubicTo(
      w * 0.30,  h * 0.27,
      w * 0.56,  h * 0.29,
      w * 0.56,  h * 0.36,
    );
    // Second dip: wide → indent (28%) at y≈54%
    path.cubicTo(
      w * 0.56,  h * 0.43,
      w * 0.29,  h * 0.49,
      w * 0.28,  h * 0.54,
    );
    // Back right: indent → (47%) at y≈73%
    path.cubicTo(
      w * 0.27,  h * 0.62,
      w * 0.48,  h * 0.67,
      w * 0.47,  h * 0.73,
    );
    // Extend to bottom (vector h=820 vs frame h=800, so slightly past bottom)
    path.lineTo(w * 0.47, h * 1.03);
    path.lineTo(0, h * 1.03);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Matches Figma Vector (node 2358-2829): x=-65, y=272, w=475, h=658
// sky/400 large diagonal blob filling lower-left area of the screen.
class _GsBlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00BCFF).withOpacity(0.25)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Blob bounding box in frame coords: left=-65/360=-0.181, top=272/800=0.340
    //   right=(−65+475)/360=1.139, bottom=(272+658)/800=1.163
    // Top boundary: single convex arc sweeping from near right-edge (y≈38%)
    // down to off-screen left (y≈51%).
    final path = Path();
    path.moveTo(w * 1.01, h * 0.38);
    path.cubicTo(
      w * 0.88, h * 0.26,
      w * 0.25, h * 0.30,
      w * -0.18, h * 0.51,
    );
    // Fill the entire bottom portion (both sides extend off-screen)
    path.lineTo(w * -0.18, h * 1.17);
    path.lineTo(w * 1.14,  h * 1.17);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
