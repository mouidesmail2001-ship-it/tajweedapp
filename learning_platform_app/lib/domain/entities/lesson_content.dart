class LessonContent {
  final String id;
  final String title;
  final String contentType;
  final String content;
  final int order;

  LessonContent({
    required this.id,
    required this.title,
    required this.contentType,
    required this.content,
    required this.order,
  });

  factory LessonContent.fromJson(Map<String, dynamic> json) {
    return LessonContent(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      contentType: json['contentType']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      order: int.tryParse(json['order']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'contentType': contentType,
      'content': content,
      'order': order,
    };
  }
}
