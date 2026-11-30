/// Dashboard KPIs (`GET /api/kpis`). Every numeric KPI the server sends is
/// kept in [values]; the common ones have typed getters.
class Kpis {
  const Kpis([this.values = const {}]);

  final Map<String, double> values;

  double? value(String key) => values[key];

  double? get placementRate => values['placementRate'];

  double? get averageAttendance => values['averageAttendance'];

  double? get atRiskStudents => values['atRiskStudents'];

  double? get openViolations => values['openViolations'];

  double? get publishedSeats => values['publishedSeats'];

  double? get certificatesIssued => values['certificatesIssued'];

  double? get offerAcceptanceRate => values['offerAcceptanceRate'];

  double? get applications => values['applications'];
}
