import 'package:flutter/material.dart';
import 'package:temanmu/core/themes/_themes.dart';

/// A titled section that groups a list of relationship cards inside
/// a frosted-glass white container.
class RelationshipSectionGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const RelationshipSectionGroup({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: FontTheme.textMedium,
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.05),
              width: 0.5,
            ),
          ),
          child: Column(
            children: List.generate(children.length, (index) {
              return Column(
                children: [
                  children[index],
                  if (index < children.length - 1) const SizedBox(height: 10),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
