import 'package:dio/dio.dart';
import '../../domain/entities/unit.dart';

class UnitsRemoteDataSource {
  final Dio dio;
  UnitsRemoteDataSource(this.dio);

  Future<List<Unit>> getUnits() async {
    final res = await dio.get('Units');
    final data = (res.data as List).cast<Map<String, dynamic>>();
    return data.map(Unit.fromJson).toList();
  }

  Future<Unit> createUnit({required String title, required String description, required int order}) async {
    final res = await dio.post('Units', data: {
      'title': title,
      'description': description,
      'order': order,
    });
    return Unit.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Unit> updateUnit({required String id, required String title, required String description, required int order}) async {
    final res = await dio.put('Units/$id', data: {
      'title': title,
      'description': description,
      'order': order,
    });
    return Unit.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deleteUnit(String id) async {
    await dio.delete('Units/$id');
  }
}
