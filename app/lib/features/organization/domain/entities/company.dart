/// Company with its contract. Status: Draft → Under Review → Approved (or Rejected).
class Company {
  Company({
    required this.id,
    required this.name,
    this.taxId,
    this.status = '',
    this.rejectionReason,
    this.contractNumber,
    this.agreedCapacity,
    this.contractStart,
    this.contractEnd,
    this.contractStatus,
  });

  final String id;
  final String name;
  final String? taxId;
  final String status;
  final String? rejectionReason;
  final String? contractNumber;
  final int? agreedCapacity;
  final DateTime? contractStart;
  final DateTime? contractEnd;
  final String? contractStatus;

  bool get isApproved => status.toLowerCase() == 'approved';
}
