import 'package:flutter/material.dart';
import 'package:temanmu/core/themes/_themes.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_avatar.dart';

/// Card for displaying a connected/pending relationship person.
/// Used in Terhubung and Menunggu tabs.
class RelationshipPersonCard extends StatelessWidget {
  final String name;
  final String role;

  /// Optional subtitle: e.g. "Terhubung sejak 05 April 2026" or "Menunggu"
  final String? subtitle;
  final String? imageUrl;

  const RelationshipPersonCard({
    super.key,
    required this.name,
    required this.role,
    this.subtitle,
    this.imageUrl,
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
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: FontTheme.captionRegular.copyWith(
                      color: const Color(0xFF4A5565),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
