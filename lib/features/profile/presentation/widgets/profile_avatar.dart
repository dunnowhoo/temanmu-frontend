import 'package:flutter/material.dart';
import 'dart:ui';

/// Profile avatar widget matching Figma design.
/// 150×150 outer circle with backdrop blur, inner 106×106 white circle with image.
/// Optional edit button (blue pencil icon) at bottom-right.
class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final dynamic selectedImage; // File? — using dynamic to avoid import
  final bool showEditButton;
  final VoidCallback? onEditTap;
  final double outerSize;
  final double innerSize;

  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.selectedImage,
    this.showEditButton = false,
    this.onEditTap,
    this.outerSize = 150,
    this.innerSize = 106,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: outerSize + 10,
        height: outerSize + 10,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer circle with backdrop blur
            Container(
              width: outerSize,
              height: outerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.30),
                border: Border.all(
                  color: Colors.white.withOpacity(0.50),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Center(
                    // Inner circle with actual image
                    child: Container(
                      width: innerSize,
                      height: innerSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipOval(child: _buildImage()),
                    ),
                  ),
                ),
              ),
            ),
            // Edit button
            if (showEditButton)
              Positioned(
                bottom: 4,
                right: 4,
                child: GestureDetector(
                  onTap: onEditTap,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF51A2FF),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF51A2FF).withOpacity(0.30),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (selectedImage != null) {
      return Image.file(
        selectedImage,
        fit: BoxFit.cover,
        width: innerSize,
        height: innerSize,
      );
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        width: innerSize,
        height: innerSize,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      width: innerSize,
      height: innerSize,
      color: const Color(0xFFF3F4F6),
      child: Icon(
        Icons.person_rounded,
        size: innerSize * 0.5,
        color: const Color(0xFF9CA3AF),
      ),
    );
  }
}
