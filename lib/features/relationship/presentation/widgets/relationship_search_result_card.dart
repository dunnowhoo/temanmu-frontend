import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:temanmu/core/themes/_themes.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_avatar.dart';

/// Card used in the "Cari" (Search) tab.
/// Shows a person with an "add" button to send a connection request.
class RelationshipSearchResultCard extends StatelessWidget {
  final String name;
  final String role;
  final String? imageUrl;
  final VoidCallback? onAddPressed;

  const RelationshipSearchResultCard({
    super.key,
    required this.name,
    required this.role,
    this.imageUrl,
    this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 2),
      ),
      child: Row(
        children: [
          RelationshipAvatar(imageUrl: imageUrl),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: FontTheme.textBold,
                ),
                const SizedBox(height: 2),
                Text(
                  role,
                  style: FontTheme.captionRegular.copyWith(
                    color: const Color(0xFF4A5565),
                  ),
                ),
              ],
            ),
          ),
          if (onAddPressed != null)
            GestureDetector(
              onTap: onAddPressed,
              child: Container(
                width: 64,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Icon(
                    PhosphorIcons.userPlus(),
                    color: const Color(0xFF51A2FF),
                    size: 20,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
