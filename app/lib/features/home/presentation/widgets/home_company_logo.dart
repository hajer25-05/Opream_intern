import 'package:flutter/material.dart';

import 'student_home_style.dart';

class HomeCompanyLogo extends StatelessWidget {
  const HomeCompanyLogo({super.key, required this.url, required this.index});

  final String? url;
  final int index;

  @override
  Widget build(BuildContext context) {
    final fallback =
        kStudentHomePlaceholderLogos[index %
            kStudentHomePlaceholderLogos.length];
    final asset = Image.asset(
      fallback,
      width: 45,
      height: 45,
      fit: BoxFit.cover,
    );
    final u = url?.trim() ?? '';
    if (u.isEmpty || !(u.startsWith('http://') || u.startsWith('https://'))) {
      return asset;
    }
    return Image.network(
      u,
      width: 45,
      height: 45,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => asset,
    );
  }
}
