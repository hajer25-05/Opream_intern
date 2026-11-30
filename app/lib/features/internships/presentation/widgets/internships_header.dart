import 'package:flutter/material.dart';

import '../../../../shared/widgets/components/back_header.dart';
import '../../../../shared/widgets/figma_icon.dart';

const _assets = 'assets/figma/internships_list';

class InternshipsHeader extends StatelessWidget {
  const InternshipsHeader({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BackHeader(
      title: 'Internships',
      onBack: onBack,
      backIcon: const FigmaIcon(
        '$_assets/arrow_back.svg',
        width: 24,
        height: 24,
      ),
    );
  }
}
