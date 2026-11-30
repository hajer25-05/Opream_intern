import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'take_attendance_tokens.dart';
import 'take_attendance_qr_token.dart';

class TakeAttendanceQrImage extends StatelessWidget {
  const TakeAttendanceQrImage({
    super.key,
    required this.token,
    this.dimmed = false,
  });

  final TakeAttendanceQrToken token;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    Widget code;
    if (token.isImage) {
      try {
        code = Image.memory(
          base64Decode(token.payload.substring(token.payload.indexOf(',') + 1)),
          width: 216,
          height: 216,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        );
      } catch (_) {
        code = const SizedBox(
          width: 216,
          height: 216,
          child: Center(child: Text('Unable to render the code.')),
        );
      }
    } else {
      code = QrImageView(
        data: token.payload,
        version: QrVersions.auto,
        size: 216,
        padding: EdgeInsets.zero,
        backgroundColor: Colors.white,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: taInk),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: taInk,
        ),
        semanticsLabel: 'Attendance check-in QR code',
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: taGrey1, width: 1.5),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: dimmed ? 0.25 : 1,
        child: code,
      ),
    );
  }
}
