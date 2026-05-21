import 'package:dio/dio.dart';
import '../../domain/entities/certificate.dart';

class CertificatesRemoteDataSource {
  final Dio dio;
  CertificatesRemoteDataSource(this.dio);

  Future<List<Certificate>> getMyCertificates() async {
    final res = await dio.get('Certificates/my');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(Certificate.fromJson).toList();
  }
}

