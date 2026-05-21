class Unit {
  final String id;
  final String title;
  final String description;
  final int order;
  final bool isActive;
  final int lessonsCount;
  final bool isAccessible;
  Unit({
    required this.id,
    required this.title,
    required this.description,
    required this.order,
    required this.isActive,
    required this.lessonsCount,
    this.isAccessible = true,
  });
  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      order: int.tryParse(json['order']?.toString() ?? '0') ?? 0,
      isActive: json['isActive'] == true || json['isActive']?.toString() == 'true',
      lessonsCount: int.tryParse(json['lessonsCount']?.toString() ?? '0') ?? 0,
      isAccessible: json['isAccessible'] == true || json['isAccessible']?.toString() == 'true',
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'order': order,
      'isActive': isActive,
      'lessonsCount': lessonsCount,
      'isAccessible': isAccessible,
    };
  }
}
