import '../../domain/entities/unit.dart';
import '../../domain/repositories/units_repository.dart';
import '../datasources/units_remote_data_source.dart';

class UnitsRepositoryImpl implements UnitsRepository {
  final UnitsRemoteDataSource remote;
  UnitsRepositoryImpl(this.remote);

  @override
  Future<List<Unit>> getUnits() => remote.getUnits();

  @override
  Future<Unit> createUnit({required String title, required String description, required int order}) {
    return remote.createUnit(title: title, description: description, order: order);
  }

  @override
  Future<Unit> updateUnit({required String id, required String title, required String description, required int order}) {
    return remote.updateUnit(id: id, title: title, description: description, order: order);
  }

  @override
  Future<void> deleteUnit(String id) => remote.deleteUnit(id);
}
