import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class RelationshipAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const RelationshipAvatar({
    super.key,
    this.imageUrl,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.2),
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
          width: size * 0.76,
          height: size * 0.76,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.76),
          ),
          child: imageUrl != null && imageUrl!.isNotEmpty
              ? Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    PhosphorIcons.user(),
                    color: const Color(0xFF51A2FF),
                    size: size * 0.4,
                  ),
                )
              : Icon(
                  PhosphorIcons.user(),
                  color: const Color(0xFF51A2FF),
                  size: size * 0.4,
                ),
        ),
      ),
    );
  }
}
