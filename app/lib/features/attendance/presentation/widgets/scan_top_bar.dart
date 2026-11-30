import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/router/routes.dart';
import 'student_attendance_common.dart';

/// Top bar of the scan screen: close, title and torch toggle.
class ScanTopBar extends StatelessWidget {
  const ScanTopBar({super.key, required this.controller});

  /// Null when a custom scanner replaces the camera (torch unavailable).
  final MobileScannerController? controller;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Row(
      children: [
        ScanRoundButton(
          icon: Icons.close_rounded,
          tooltip: 'Close',
          onTap: () => context.canPop()
              ? context.pop()
              : context.go(Routes.studentAttendance),
        ),
        const Expanded(
          child: Text(
            'Check in',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        _torchButton(),
      ],
    ),
  );

  Widget _torchButton() {
    final ctrl = controller;
    if (ctrl == null) {
      return const ScanRoundButton(
        icon: Icons.flashlight_off_rounded,
        tooltip: 'Torch unavailable',
        onTap: null,
      );
    }
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: ctrl,
      builder: (context, state, _) {
        final on = state.torchState == TorchState.on;
        final available = state.torchState != TorchState.unavailable;
        return ScanRoundButton(
          icon: on ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
          tooltip: on ? 'Turn torch off' : 'Turn torch on',
          active: on,
          onTap: available
              ? () async {
                  try {
                    await ctrl.toggleTorch();
                  } catch (_) {}
                }
              : null,
        );
      },
    );
  }
}

class ScanRoundButton extends StatelessWidget {
  const ScanRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: active ? Colors.white : const Color(0x33FFFFFF),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            size: 22,
            color: active
                ? kAttPrimary
                : (onTap == null ? const Color(0x80FFFFFF) : Colors.white),
          ),
        ),
      ),
    ),
  );
}
