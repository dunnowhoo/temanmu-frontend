import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Reusable menu card for profile page.
/// Matches Figma: gray/50 bg (#F9FAFB), gray/200 border (#E5E7EB),
/// rounded-24, with title + subtitle + optional trailing chevron.
class ProfileMenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showChevron;
  final VoidCallback? onTap;
  final Widget? customContent;

  const ProfileMenuCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.showChevron = true,
    this.onTap,
    this.customContent,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF101828),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF4A5565),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showChevron)
                  Icon(
                    PhosphorIcons.caretRight(PhosphorIconsStyle.bold),
                    size: 18,
                    color: const Color(0xFF9CA3AF),
                  ),
              ],
            ),
            if (customContent != null) ...[
              const SizedBox(height: 12),
              customContent!,
            ],
          ],
        ),
      ),
    );
  }
}
