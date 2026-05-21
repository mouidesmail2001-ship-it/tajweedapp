import '../../../domain/entities/certificate.dart';

abstract class CertificatesState {}
class CertificatesInitial extends CertificatesState {}
class CertificatesLoading extends CertificatesState {}
class CertificatesError extends CertificatesState {
  final String message;
  CertificatesError(this.message);
}
class MyCertificatesLoaded extends CertificatesState {
  final List<Certificate> list;
  MyCertificatesLoaded(this.list);
}

