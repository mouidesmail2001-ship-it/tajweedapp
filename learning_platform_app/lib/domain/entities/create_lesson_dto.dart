class CreateLessonDto {
  final String title;
  final String description;
  final int order;
  final bool isPublished;
  final String unitId;
  final List<LessonContentDto> contents;

  CreateLessonDto({
    required this.title,
    required this.description,
    required this.order,
    required this.isPublished,
    required this.unitId,
    required this.contents,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'order': order,
      'isPublished': isPublished,
      'unitId': unitId,
      'contents': contents.map((v) => v.toJson()).toList(),
    };
  }
}

class LessonContentDto {
  final String title;
  final String contentType;
  final String content;
  final int order;

  LessonContentDto({
    required this.title,
    required this.contentType,
    required this.content,
    required this.order,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'contentType': contentType,
      'content': content,
      'order': order,
    };
  }
}
