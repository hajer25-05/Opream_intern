import 'package:flutter/material.dart';

import '../../../../shared/widgets/components/app_search_bar.dart';
import '../../../../shared/widgets/figma_icon.dart';

const _assets = 'assets/figma/internships_list';

class InternshipsSearchBar extends StatelessWidget {
  const InternshipsSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSort,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    return AppSearchBar(
      controller: controller,
      iconAsset: '$_assets/search.svg',
      onChanged: onChanged,
      hintText: 'Search internships…',
      outerPadding: const EdgeInsetsDirectional.only(start: 29, end: 24),
      trailing: Semantics(
        button: true,
        label: 'Sort',
        child: InkResponse(
          onTap: onSort,
          radius: 20,
          // 40 wide x the field's inner height; the glyph keeps its 8 px inset.
          child: const SizedBox(
            width: 40,
            height: 33,
            child: Center(
              child: FigmaIcon('$_assets/sort.svg', width: 24, height: 24),
            ),
          ),
        ),
      ),
    );
  }
}
