import 'package:flutter/material.dart';

import 'student_home_style.dart';

class HomeCardShell extends StatelessWidget {
  const HomeCardShell({
    super.key,
    required this.onTap,
    required this.child,
    required this.label,
  });

  final VoidCallback onTap;
  final Widget child;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: kStudentHomeCardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(height: 103, child: child),
          ),
        ),
      ),
    );
  }
}
