import '../entities/kpis.dart';
import '../repositories/reports_repository.dart';

class GetKpis {
  const GetKpis(this._repository);

  final ReportsRepository _repository;

  Future<Kpis> call() => _repository.getKpis();
}
