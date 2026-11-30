/// A track (seat pool) inside an opportunity.
class OpportunityTrack {
  OpportunityTrack({
    required this.id,
    required this.title,
    this.seats = 0,
    this.seatsLeft,
    this.mentorId,
  });

  final String id;
  final String title;
  final int seats;
  final int? seatsLeft;

  /// Mentor assigned to the track (`tracks: [{title, seats, mentorId}]`).
  final String? mentorId;
}

class Opportunity {
  Opportunity({
    required this.id,
    required this.title,
    required this.companyName,
    this.companyLogoUrl,
    this.location,
    this.workMode,
    this.employmentType,
    this.description = '',
    this.departments = const [],
    this.requirements = const [],
    this.durationText,
    this.startDate,
    this.endDate,
    this.deadline,
    this.createdAt,
    this.tracks = const [],
    this.status = '',
    this.imageUrl,
    this.companyId,
    this.seasonId,
  });

  final String id;
  final String title;
  final String companyName;
  final String? companyId;
  final String? seasonId;
  final String? companyLogoUrl;
  final String? location;

  /// Remote / Hybrid / On-site.
  final String? workMode;

  /// Full time / Part time.
  final String? employmentType;
  final String description;
  final List<String> departments;
  final List<String> requirements;
  final String? durationText;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? deadline;
  final DateTime? createdAt;
  final List<OpportunityTrack> tracks;
  final String status;
  final String? imageUrl;

  /// "3 months" etc. Derived from dates when no explicit text exists.
  String? get duration {
    if (durationText != null && durationText!.isNotEmpty) return durationText;
    if (startDate != null && endDate != null) {
      final days = endDate!.difference(startDate!).inDays;
      if (days <= 0) return null;
      if (days < 28) return '${(days / 7).round().clamp(1, 4)} weeks';
      final months = (days / 30).round();
      return '$months month${months == 1 ? '' : 's'}';
    }
    return null;
  }

  /// Date shown on cards (posting date, else start date, else deadline).
  DateTime? get displayDate => createdAt ?? startDate ?? deadline;
}
