import '../entities/export_job.dart';
import '../repositories/reports_repository.dart';

class CreateExport {
  const CreateExport(this._repository);

  final ReportsRepository _repository;

  Future<ExportJob> call(String type) => _repository.createExport(type);
}
