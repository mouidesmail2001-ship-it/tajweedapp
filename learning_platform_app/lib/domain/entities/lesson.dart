import 'lesson_content.dart';

class Lesson {
  final String id;
  final String title;
  final String description;
  final int order;
  final bool isPublished;
  final String unitId;
  final List<LessonContent> contents;

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.order,
    required this.isPublished,
    required this.unitId,
    this.contents = const [],
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    var list = json['contents'] as List? ?? [];
    List<LessonContent> contentList = list.map((i) => LessonContent.fromJson(i)).toList();

    return Lesson(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      order: int.tryParse(json['order']?.toString() ?? '0') ?? 0,
      isPublished: json['isPublished'] == true || json['isPublished']?.toString() == 'true',
      unitId: json['unitId']?.toString() ?? '',
      contents: contentList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'order': order,
      'isPublished': isPublished,
      'unitId': unitId,
      'contents': contents.map((v) => v.toJson()).toList(),
    };
  }
}
