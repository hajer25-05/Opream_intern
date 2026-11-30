import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';

const _kPrimary = Color(0xFF1D4DA1);

class ActivationLinkButton extends StatelessWidget {
  const ActivationLinkButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          // 12 above matches the design gap; the padding keeps a 44px target.
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FigmaIcon(icon, width: 20, height: 20),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _kPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
