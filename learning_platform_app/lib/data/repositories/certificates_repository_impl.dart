import '../../domain/entities/certificate.dart';
import '../../domain/repositories/certificates_repository.dart';
import '../datasources/certificates_remote_data_source.dart';

class CertificatesRepositoryImpl implements CertificatesRepository {
  final CertificatesRemoteDataSource remote;
  CertificatesRepositoryImpl(this.remote);

  @override
  Future<List<Certificate>> getMyCertificates() => remote.getMyCertificates();
}

