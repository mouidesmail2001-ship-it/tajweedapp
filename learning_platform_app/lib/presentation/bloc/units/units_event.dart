import 'package:equatable/equatable.dart';

abstract class UnitsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadUnits extends UnitsEvent {}

class CreateUnitEvent extends UnitsEvent {
  final String title;
  final String description;
  final int order;
  CreateUnitEvent(this.title, this.description, this.order);
  @override
  List<Object?> get props => [title, description, order];
}

class UpdateUnitEvent extends UnitsEvent {
  final String id;
  final String title;
  final String description;
  final int order;
  UpdateUnitEvent(this.id, this.title, this.description, this.order);
  @override
  List<Object?> get props => [id, title, description, order];
}

class DeleteUnitEvent extends UnitsEvent {
  final String id;
  DeleteUnitEvent(this.id);
  @override
  List<Object?> get props => [id];
}
