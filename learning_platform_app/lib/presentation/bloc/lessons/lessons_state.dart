import 'package:equatable/equatable.dart';
import '../../../domain/entities/lesson.dart';

abstract class LessonsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LessonsInitial extends LessonsState {}

class LessonsLoading extends LessonsState {}

class LessonsLoaded extends LessonsState {
  final List<Lesson> lessons;
  LessonsLoaded(this.lessons);
  @override
  List<Object?> get props => [lessons];
}

class LessonDetailLoaded extends LessonsState {
  final Lesson lesson;
  LessonDetailLoaded(this.lesson);
  @override
  List<Object?> get props => [lesson];
}

class LessonOperationSuccess extends LessonsState {
  final String message;
  LessonOperationSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

class LessonError extends LessonsState {
  final String message;
  LessonError(this.message);
  @override
  List<Object?> get props => [message];
}
