import 'package:equatable/equatable.dart';
import '../../../domain/entities/create_lesson_dto.dart';

abstract class LessonsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadLessonsByUnit extends LessonsEvent {
  final String unitId;
  final bool isAdmin;
  LoadLessonsByUnit(this.unitId, {this.isAdmin = false});
  @override
  List<Object?> get props => [unitId, isAdmin];
}

class LoadLessonDetail extends LessonsEvent {
  final String id;
  final bool isAdmin;
  LoadLessonDetail(this.id, {this.isAdmin = false});
  @override
  List<Object?> get props => [id, isAdmin];
}

class CreateLessonEvent extends LessonsEvent {
  final CreateLessonDto dto;
  CreateLessonEvent(this.dto);
  @override
  List<Object?> get props => [dto];
}

class UpdateLessonEvent extends LessonsEvent {
  final String id;
  final CreateLessonDto dto;
  UpdateLessonEvent(this.id, this.dto);
  @override
  List<Object?> get props => [id, dto];
}

class DeleteLessonEvent extends LessonsEvent {
  final String id;
  final String unitId; // to reload list
  DeleteLessonEvent(this.id, this.unitId);
  @override
  List<Object?> get props => [id, unitId];
}

class TogglePublishEvent extends LessonsEvent {
  final String id;
  final String unitId;
  TogglePublishEvent(this.id, this.unitId);
  @override
  List<Object?> get props => [id, unitId];
}

class MarkLessonCompletedEvent extends LessonsEvent {
  final String id;
  MarkLessonCompletedEvent(this.id);
  @override
  List<Object?> get props => [id];
}
