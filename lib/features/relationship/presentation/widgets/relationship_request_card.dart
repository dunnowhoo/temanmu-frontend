import 'package:flutter/material.dart';
import 'package:temanmu/core/themes/_themes.dart';
import 'package:temanmu/features/relationship/presentation/widgets/relationship_avatar.dart';

/// Card used in the Permintaan (incoming requests) page.
/// Shows accept ("Terima") and reject ("Tolak") action buttons.
class RelationshipRequestCard extends StatelessWidget {
  final String name;
  final String role;
  final String? imageUrl;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const RelationshipRequestCard({
    super.key,
    required this.name,
    required this.role,
    this.imageUrl,
    this.onAccept,
    this.onReject,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Person info row
          Row(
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
            ],
          ),
          const SizedBox(height: 12),
          // Action buttons row
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onAccept,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDBEAFE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        'Terima',
                        style: FontTheme.textMedium.copyWith(
                          color: const Color(0xFF1C398E),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: onReject,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFFC9C9),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Tolak',
                        style: FontTheme.textMedium.copyWith(
                          color: const Color(0xFFFF6467),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
