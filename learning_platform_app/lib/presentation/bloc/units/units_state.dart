import 'package:equatable/equatable.dart';
import '../../../domain/entities/unit.dart';

abstract class UnitsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UnitsInitial extends UnitsState {}

class UnitsLoading extends UnitsState {}

class UnitsLoaded extends UnitsState {
  final List<Unit> units;
  UnitsLoaded(this.units);
  @override
  List<Object?> get props => [units];
}

class UnitsError extends UnitsState {
  final String message;
  UnitsError(this.message);
  @override
  List<Object?> get props => [message];
}
