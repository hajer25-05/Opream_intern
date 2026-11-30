import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

// Screen tokens: exact Figma values (node 61:845, design/specs/mentor_home.exact.md).
const kMhSearchFill = Color(0x2B4D8DFF); // #4D8DFF @ 17%
const kMhSearchBorder = Color(0x455B5454); // #5B5454 @ 27%
const kMhSearchHint = Color(0x6B4D8DFF); // #4D8DFF @ 42%
const kMhCardBorder = Color(0x301D4DA1); // #1D4DA1 @ 18.8%
const kMhDivider = Color(0x631D4DA1); // #1D4DA1 @ 39%
const kMhProgressTrack = Color(0x8A5B5454); // #5B5454 @ 54%
const kMhInfoCircle = Color(0x591D4DA1); // #1D4DA1 @ 35%
const kMhSuccessFill = Color(0x8016A34A); // #16A34A @ 50% (style 1:7)

const kMhAssets = 'assets/figma/mentor_home';
const kMhBellAsset = '$kMhAssets/bell.svg';
const kMhSearchAsset = '$kMhAssets/search.svg';
const kMhChevronAsset = '$kMhAssets/chevron_right.svg';
const kMhReportIcon = '$kMhAssets/activity_report.svg';
const kMhCompletedIcon = '$kMhAssets/activity_completed.svg';
const kMhStudentsIcon = '$kMhAssets/nav_students.svg';
const kMhHeroAsset = '$kMhAssets/hero_banner_3x.png';
const kMhAvatarMale = '$kMhAssets/avatar_male_3x.png';
const kMhAvatarFemale = '$kMhAssets/avatar_female_3x.png';

// Inter, Figma "auto" line height (1.21 x size), letter-spacing 0 (theme).
const kMhGreeting = TextStyle(
  fontSize: 16,
  height: 1.21,
  fontWeight: FontWeight.w600,
  color: AppColors.textPrimary,
);
const kMhTagline = TextStyle(
  fontSize: 14,
  height: 1.21,
  fontWeight: FontWeight.w400,
  color: AppColors.textSecondary,
);
const kMhHint = TextStyle(
  fontSize: 14,
  height: 1.21,
  fontWeight: FontWeight.w400,
  color: kMhSearchHint,
);
const kMhSectionTitle = TextStyle(
  fontSize: 20,
  height: 1.21,
  fontWeight: FontWeight.w600,
  color: AppColors.textPrimary,
);
const kMhLink = TextStyle(
  fontSize: 12,
  height: 1.21,
  fontWeight: FontWeight.w600,
  color: AppColors.primary,
);
const kMhCardName = TextStyle(
  fontSize: 12,
  height: 1.21,
  fontWeight: FontWeight.w600,
  color: AppColors.textPrimary,
);
const kMhSmall = TextStyle(
  fontSize: 10,
  height: 1.21,
  fontWeight: FontWeight.w400,
  color: AppColors.textSecondary,
);
const kMhActivityTitle = TextStyle(
  fontSize: 12,
  height: 1.21,
  fontWeight: FontWeight.w600,
  color: AppColors.textPrimary,
);
