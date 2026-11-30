import 'package:flutter/material.dart';

import '../../../../shared/widgets/figma_icon.dart';
import 'students_tokens.dart';

class StudentsSearchBar extends StatelessWidget {
  const StudentsSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 16, end: 37),
    child: Container(
      height: 35,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: msSearchFill,
        border: Border.all(color: msSearchBorder),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const SizedBox(width: 9),
          const FigmaIcon('$msAssets/search.svg', width: 24, height: 24),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: msText(14, FontWeight.w400, msOnSurface),
              cursorColor: msPrimary,
              decoration: InputDecoration(
                hintText: 'Search students..',
                hintStyle: msText(14, FontWeight.w400, msSearchHint),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    ),
  );
}
