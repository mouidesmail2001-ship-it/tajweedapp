import '../entities/unit.dart';

abstract class UnitsRepository {
  Future<List<Unit>> getUnits();
  Future<Unit> createUnit({required String title, required String description, required int order});
  Future<Unit> updateUnit({required String id, required String title, required String description, required int order});
  Future<void> deleteUnit(String id);
}
