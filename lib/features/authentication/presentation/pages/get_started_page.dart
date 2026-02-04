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
        // Top left wave decoration
        Positioned(
          top: 0,
          left: 0,
          child: CustomPaint(
            size: Size(screenSize.width * 0.8, screenSize.height * 0.5),
            painter: TopLeftWavePainter(),
          ),
        ),
        
        // Bottom left wave decoration
        Positioned(
          bottom: 0,
          left: -65,
          child: CustomPaint(
            size: Size(screenSize.width * 1.2, screenSize.height * 0.5),
            painter: BottomLeftWavePainter(),
          ),
        ),
        
        // Top right ellipse decoration
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 280,
            height: 275,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.8,
                colors: [
                  const Color(0xFF00BCFF).withOpacity(0.2),
                  const Color(0xFF00BCFF).withOpacity(0.05),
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

// Custom painter for top left wave
class TopLeftWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00BCFF).withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width * 0.4, 0);
    path.quadraticBezierTo(
      size.width * 0.35,
      size.height * 0.3,
      size.width * 0.5,
      size.height * 0.5,
    );
    path.quadraticBezierTo(
      size.width * 0.6,
      size.height * 0.7,
      size.width * 0.3,
      size.height * 0.85,
    );
    path.quadraticBezierTo(
      size.width * 0.1,
      size.height * 0.95,
      0,
      size.height,
    );
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for bottom left wave
class BottomLeftWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00BCFF).withOpacity(0.12)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.2);
    path.quadraticBezierTo(
      size.width * 0.2,
      size.height * 0.1,
      size.width * 0.4,
      size.height * 0.25,
    );
    path.quadraticBezierTo(
      size.width * 0.6,
      size.height * 0.4,
      size.width * 0.8,
      size.height * 0.35,
    );
    path.quadraticBezierTo(
      size.width * 0.95,
      size.height * 0.32,
      size.width,
      size.height * 0.5,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
