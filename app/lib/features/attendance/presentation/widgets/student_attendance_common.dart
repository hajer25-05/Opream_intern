// Shared tokens and helpers for the student attendance screens
// (StudentAttendanceScreen + AttendanceScanScreen).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/app_exception.dart';
import '../../../sessions/domain/entities/training_session.dart';
import '../../domain/entities/attendance_record.dart';

// ---------------------------------------------------------------------------
// Tokens (app visual language: primary #1D4DA1, 20-radius bordered cards).
// ---------------------------------------------------------------------------
const kAttPrimary = Color(0xFF1D4DA1);
const kAttInk = Color(0xFF191C1D);
const kAttMuted = Color(0xFF424656);
const kAttSecondary = Color(0xFF565E74);
const kAttBorder = Color(0x4F1D4DA1); // rgba(29,77,161,0.31)
const kAttPanel = Color(0xFFF3F4F5);
const kAttTrack = Color(0xFFE1E3E4);
const kAttChipBg = Color(0xFFDAE2FD);
const kAttGreen = Color(0xFF006645);
const kAttGreenBg = Color(0xFFD5F5E6);
const kAttAmber = Color(0xFF8A5100);
const kAttAmberBg = Color(0xFFFFEDD1);
const kAttRed = Color(0xFFBA1A1A);
const kAttRedBg = Color(0xFFFFDAD6);
const kAttGreyBg = Color(0xFFEDEEEF);

/// Late if checked in more than this after the session start (SRS M13).
const kLateAfter = Duration(minutes: 10);

const kBackArrow = 'assets/figma/application_details/back_arrow.svg';

// ---------------------------------------------------------------------------
// Session helpers
// ---------------------------------------------------------------------------

/// Online sessions may check in without GPS (SRS M13).
bool sessionIsOnline(TrainingSession s) {
  if (s.declaredOnline) return true;
  if ((s.type ?? '').toLowerCase().contains('online')) return true;
  return s.meetingUrl != null && s.location == null;
}

/// The student's own attendance for [s]: embedded in the session or matched
/// from the records.
AttendanceRecord? recordFor(TrainingSession s, List<AttendanceRecord> records) {
  final own = s.myAttendance;
  if (own != null) return own;
  for (final r in records) {
    if (r.sessionId != null && r.sessionId == s.id) return r;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Location
// ---------------------------------------------------------------------------

enum LocationIssue { servicesOff, denied, deniedForever, timeout, error }

class LocationOutcome {
  const LocationOutcome.ok(Position this.position) : issue = null;

  const LocationOutcome.fail(LocationIssue this.issue) : position = null;
  final Position? position;
  final LocationIssue? issue;
}

/// Requests permission (if needed) and reads a fresh, high-accuracy fix.
Future<LocationOutcome> acquireLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled())
      return const LocationOutcome.fail(LocationIssue.servicesOff);
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied)
      perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.deniedForever)
      return const LocationOutcome.fail(LocationIssue.deniedForever);
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.unableToDetermine) {
      return const LocationOutcome.fail(LocationIssue.denied);
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return LocationOutcome.ok(pos);
  } on TimeoutException {
    return const LocationOutcome.fail(LocationIssue.timeout);
  } catch (_) {
    return const LocationOutcome.fail(LocationIssue.error);
  }
}

String locationIssueText(LocationIssue issue) => switch (issue) {
  LocationIssue.servicesOff =>
    'Location services are turned off. Turn them on so we can confirm you are at the training location.',
  LocationIssue.denied =>
    'Opream needs your location to confirm you are at the training location.',
  LocationIssue.deniedForever =>
    'Location access is blocked for Opream. Allow it in Settings to check in at the training location.',
  LocationIssue.timeout =>
    "We couldn't get a GPS fix. Move closer to a window or step outside, then try again.",
  LocationIssue.error => "We couldn't read your location. Please try again.",
};

/// Opens the right settings page for [issue].
Future<void> openLocationFix(LocationIssue issue) async {
  try {
    if (issue == LocationIssue.servicesOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  } catch (_) {}
}

// ---------------------------------------------------------------------------
// Error mapping
// ---------------------------------------------------------------------------

enum CheckInError { qrExpired, location, alreadyCheckedIn, offline, other }

bool _hasAny(String text, List<String> needles) => needles.any(text.contains);

const _kQrWords = [
  'qr',
  'token',
  'expire',
  'reused',
  'already used',
  'invalid code',
  'signature',
];
const _kLocationCodeWords = [
  'geo',
  'location',
  'gps',
  'mock',
  'distance',
  'radius',
  'coordinates',
];
const _kLocationMsgWords = [
  'geofence',
  'geo-fence',
  'location',
  'gps',
  'mock',
  'distance',
  'radius',
  'coordinates',
];
const _kOutsidePlaces = ['branch', 'premises', 'area', 'site'];
const _kWindowWords = [
  'time window',
  'not started',
  'has ended',
  'not open',
  'closed',
  'too early',
  'too late',
];

/// Maps a check-in failure to friendly copy. The server's machine `code` wins
/// when it identifies the cause; otherwise the message is matched against
/// specific keywords. 4xx replies that match neither QR nor location fall back
/// to the server's own message (e.g. "Check-in is outside the allowed time
/// window", "Session has not started").
CheckInError classifyCheckInError(AppException e) {
  if (e.isNetwork || e.code == 'OFFLINE') return CheckInError.offline;
  if (e.statusCode == 409) return CheckInError.alreadyCheckedIn;
  final status = e.statusCode;
  if (status != 422 && status != 400 && status != 403)
    return CheckInError.other;

  final code = (e.code ?? '').toLowerCase();
  if (code.isNotEmpty) {
    if (_hasAny(code, ['already', 'duplicate']))
      return CheckInError.alreadyCheckedIn;
    if (_hasAny(code, _kLocationCodeWords)) return CheckInError.location;
    if (_hasAny(code, _kQrWords)) return CheckInError.qrExpired;
  }

  final msg = e.message.toLowerCase();
  if (_hasAny(msg, _kWindowWords)) return CheckInError.other;
  final outsidePlace =
      msg.contains('outside the') && _hasAny(msg, _kOutsidePlaces);
  if (outsidePlace || _hasAny(msg, _kLocationMsgWords))
    return CheckInError.location;
  if (_hasAny(msg, _kQrWords)) return CheckInError.qrExpired;
  // A bare 422 with neither a code nor a server message: per SRS M13 the
  // expired/reused QR is the expected cause.
  if (status == 422 && code.isEmpty && msg == 'please check the entered data.')
    return CheckInError.qrExpired;
  return CheckInError.other;
}
