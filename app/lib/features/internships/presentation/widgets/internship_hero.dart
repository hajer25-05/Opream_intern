import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

const _assetDir = 'assets/figma/internship_detail';
const _heroPlaceholder = '$_assetDir/hero_placeholder.png';

class InternshipHero extends StatelessWidget {
  const InternshipHero({
    super.key,
    required this.imageUrl,
    required this.onBack,
  });

  final String? imageUrl;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    const placeholder = Image(
      image: AssetImage(_heroPlaceholder),
      fit: BoxFit.cover,
    );
    final url = imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 210,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url != null && url.startsWith('http'))
              Image.network(
                url,
                fit: BoxFit.cover,
                // Show the design placeholder until the first frame arrives.
                frameBuilder: (_, child, frame, sync) =>
                    sync || frame != null ? child : placeholder,
                errorBuilder: (_, _, _) => placeholder,
              )
            else
              placeholder,
            const ColoredBox(color: AppColors.primaryA50),
            // Back navigation is not drawn in the design; a discreet overlay
            // button keeps it reachable without changing the layout.
            PositionedDirectional(
              top: 10,
              start: 10,
              child: Material(
                color: const Color(0x33FFFFFF),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onBack,
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: Colors.white,
                      semanticLabel: 'Back',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
