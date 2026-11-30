import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';

class NavTab {
  const NavTab(this.label, this.asset, {this.clipOversized = false});

  final String label;
  final String asset;

  /// Some exported icons carry clipped extra layers (e.g. the 44x59
  /// "Desk_light" internships glyph); render them top-left clipped to 24x24.
  final bool clipOversized;
}

const studentTabs = [
  NavTab('Home', 'assets/figma/shared/student_nav_home.svg'),
  NavTab('Exams', 'assets/figma/shared/student_nav_exams.svg'),
  NavTab(
    'Internships',
    'assets/figma/shared/student_nav_internships.svg',
    clipOversized: true,
  ),
  NavTab('Applications', 'assets/figma/shared/student_nav_applications.svg'),
  NavTab('Profile', 'assets/figma/shared/student_nav_profile.svg'),
];

const mentorTabs = [
  NavTab('Home', 'assets/figma/shared/mentor_nav_home.svg'),
  NavTab('Students', 'assets/figma/shared/mentor_nav_students.svg'),
  NavTab('Sessions', 'assets/figma/shared/mentor_nav_sessions.svg'),
  NavTab('Tasks', 'assets/figma/shared/mentor_nav_tasks.svg'),
  NavTab('Reports', 'assets/figma/shared/mentor_nav_reports.svg'),
];

/// Scaffold hosting a [StatefulNavigationShell] with the design's bottom nav.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.tabs});

  final StatefulNavigationShell shell;
  final List<NavTab> tabs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppBottomNav(
        tabs: tabs,
        currentIndex: shell.currentIndex,
        onTap: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}

/// Bottom nav per Figma (node 58:1150): white, 1px accent@40% border,
/// top corners radius 10, height 81, Inter 400 12 labels.
/// The design shows no active state; the active tab is tinted brand blue.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  });

  final List<NavTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
        border: Border(
          top: BorderSide(color: AppColors.accentA40),
          left: BorderSide(color: AppColors.accentA40),
          right: BorderSide(color: AppColors.accentA40),
        ),
      ),
      padding: EdgeInsets.only(bottom: bottomInset > 0 ? bottomInset - 8 : 0),
      child: SizedBox(
        height: 81,
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: _NavItem(
                  tab: tabs[i],
                  active: i == currentIndex,
                  onTap: () => onTap(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.active,
    required this.onTap,
  });

  final NavTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : null;
    Widget icon = SvgPicture.asset(
      tab.asset,
      colorFilter: color == null
          ? null
          : ColorFilter.mode(color, BlendMode.srcIn),
    );
    if (tab.clipOversized) {
      icon = ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 44,
          maxWidth: 44,
          minHeight: 59,
          maxHeight: 59,
          child: icon,
        ),
      );
    }
    return Semantics(
      button: true,
      selected: active,
      label: tab.label,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 24, height: 24, child: Center(child: icon)),
              const SizedBox(height: 8),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? AppColors.primary : AppColors.navLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
