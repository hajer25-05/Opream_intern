import 'package:flutter/material.dart';

/// Title + hint shown under the scan window.
class ScanInstruction extends StatelessWidget {
  const ScanInstruction({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'Scan the QR code shown by your mentor',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'The code refreshes every few seconds — hold steady and it scans automatically.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, height: 1.4, color: Color(0xCCFFFFFF)),
        ),
      ],
    );
  }
}
