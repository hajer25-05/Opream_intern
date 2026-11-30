import 'package:flutter/material.dart';

import 'mentor_home_style.dart';

/// `#1D4DA1`@80% + the graduates image @20%, exported at 3x with the rounded
/// corners baked in. The hidden Figma children (copy + button) are not drawn.
class MentorHeroBanner extends StatelessWidget {
  const MentorHeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 152,
          child: Image.asset(
            kMhHeroAsset,
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
          ),
        ),
      ),
    );
  }
}
