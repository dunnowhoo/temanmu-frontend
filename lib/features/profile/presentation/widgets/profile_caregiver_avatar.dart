import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Small caregiver/user avatar thumbnail with gradient border.
/// Matches Figma node 2254-1955: 60×60 (scalable), rounded-12,
/// gradient top→bottom from #51A2FF @28% to white @132%.
class ProfileCaregiverAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final double size;
  final bool showName;

  const ProfileCaregiverAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = 50,
    this.showName = false,
  });

  @override
  Widget build(BuildContext context) {
    // Proportions from Figma: outerRadius=size*0.2, innerSize=size*0.76
    final outerRadius = size * 0.2;
    final innerSize = size * 0.76;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Outer gradient frame
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(outerRadius),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF51A2FF),
                Color(0xFF51A2FF),
                Color(0xFFCAE2FF),
              ],
              stops: [0.0, 0.28, 1.0],
            ),
          ),
          child: Center(
            child: Container(
              width: innerSize,
              height: innerSize,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(innerSize),
              ),
              child: _buildImage(innerSize),
            ),
          ),
        ),
        if (showName && name != null) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: size + 10,
            child: Text(
              name!,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4A5565),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildImage(double innerSize) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        width: innerSize,
        height: innerSize,
        errorBuilder: (_, __, ___) => _placeholder(innerSize),
      );
    }
    return _placeholder(innerSize);
  }

  Widget _placeholder(double innerSize) {
    return Container(
      width: innerSize,
      height: innerSize,
      color: const Color(0xFFF3F4F6),
      child: Icon(
        PhosphorIcons.user(),
        size: size * 0.4,
        color: const Color(0xFF51A2FF),
      ),
    );
  }
}
