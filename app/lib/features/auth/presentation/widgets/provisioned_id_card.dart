import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';

const _kTextSecondary = Color(0xFF5B5454);
const _kSuccess50 = Color(0x8016A34A);
const _kIdCard = Color(0x451D4DA1);
const _kAssets = 'assets/figma/activate';

class ProvisionedIdCard extends StatelessWidget {
  const ProvisionedIdCard({
    super.key,
    required this.email,
    required this.hasToken,
  });

  final String? email;
  final bool hasToken;

  @override
  Widget build(BuildContext context) {
    final known = email != null;
    final value =
        email ??
        (hasToken
            ? 'Linked to your activation code'
            : 'No activation link detected');
    // Fixed-height card with positioned text: cap text scaling so large
    // accessibility sizes can't make the two lines overlap or clip.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: _card(known, value),
    );
  }

  Widget _card(bool known, String value) {
    return Container(
      height: 78,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: _kIdCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          const PositionedDirectional(
            start: 10,
            top: 18,
            child: FigmaIcon(
              '$_kAssets/book_duotone.svg',
              width: 24,
              height: 24,
            ),
          ),
          const PositionedDirectional(
            start: 48,
            top: 19,
            child: Text(
              'Provisioned ID',
              style: TextStyle(fontSize: 10, color: _kTextSecondary),
            ),
          ),
          PositionedDirectional(
            start: 41,
            end: known ? 91 : 12,
            top: 37,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: known ? Colors.black : _kTextSecondary,
              ),
            ),
          ),
          if (known)
            PositionedDirectional(
              end: 12,
              top: 29,
              child: Container(
                width: 71,
                height: 27,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _kSuccess50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Verified',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
