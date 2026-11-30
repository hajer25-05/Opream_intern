import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'student_details_tokens.dart';

class DetailsBackButton extends StatelessWidget {
  const DetailsBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Back',
    child: InkResponse(
      onTap: onTap,
      radius: 20,
      child: const SizedBox(
        width: 40,
        height: 40,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: 12, top: 12),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: FigmaIcon('$sdAssets/back_arrow.svg', width: 16, height: 16),
          ),
        ),
      ),
    ),
  );
}
