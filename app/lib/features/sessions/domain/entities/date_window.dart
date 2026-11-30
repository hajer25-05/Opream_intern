/// Sessions in a date window (e.g. the visible week).
class DateWindow {
  const DateWindow(this.from, this.to);

  final DateTime from;
  final DateTime to;

  static DateWindow weekOf(DateTime d) {
    final start = DateTime(
      d.year,
      d.month,
      d.day,
    ).subtract(Duration(days: d.weekday - 1));
    return DateWindow(start, start.add(const Duration(days: 7)));
  }

  @override
  bool operator ==(Object other) =>
      other is DateWindow && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}
