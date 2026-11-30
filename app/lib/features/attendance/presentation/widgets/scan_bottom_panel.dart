import 'package:flutter/material.dart';

import 'student_attendance_common.dart';

/// White bottom panel of the scan screen: location hint + manual code entry.
class ScanBottomPanel extends StatelessWidget {
  const ScanBottomPanel({super.key, required this.onEnterManually});

  /// Null disables the button (a check-in is in progress).
  final VoidCallback? onEnterManually;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(Icons.my_location_rounded, size: 18, color: kAttPrimary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your location is verified against the training branch when you check in.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: kAttMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 53,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onEnterManually,
              icon: const Icon(Icons.keyboard_alt_outlined, size: 20),
              label: const Text('Enter code manually'),
              style: OutlinedButton.styleFrom(
                foregroundColor: kAttPrimary,
                side: const BorderSide(color: kAttPrimary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
