import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/certificates_repository.dart';
import 'certificates_event.dart';
import 'certificates_state.dart';

class CertificatesBloc extends Bloc<CertificatesEvent, CertificatesState> {
  final CertificatesRepository repo;
  CertificatesBloc(this.repo) : super(CertificatesInitial()) {
    on<LoadMyCertificates>(_onLoad);
  }

  Future<void> _onLoad(LoadMyCertificates event, Emitter<CertificatesState> emit) async {
    emit(CertificatesLoading());
    try {
      final list = await repo.getMyCertificates();
      emit(MyCertificatesLoaded(list));
    } catch (e) {
      emit(CertificatesError(e.toString()));
    }
  }
}

