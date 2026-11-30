import 'dart:async';

import 'package:flutter/material.dart';

/// Rebuilds [builder] once a second while [enabled] — keeps per-second UI
/// (countdowns) from rebuilding the whole screen and the QR code.
class TakeAttendanceTicker extends StatefulWidget {
  const TakeAttendanceTicker({
    super.key,
    required this.builder,
    this.enabled = true,
  });

  final WidgetBuilder builder;
  final bool enabled;

  @override
  State<TakeAttendanceTicker> createState() => _TakeAttendanceTickerState();
}

class _TakeAttendanceTickerState extends State<TakeAttendanceTicker> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(TakeAttendanceTicker old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.enabled) {
      _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
