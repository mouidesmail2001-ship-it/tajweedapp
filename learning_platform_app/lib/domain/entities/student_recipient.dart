class StudentRecipient {
  final String id;
  final String name;

  StudentRecipient({required this.id, required this.name});

  factory StudentRecipient.fromJson(Map<String, dynamic> json) {
    return StudentRecipient(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}
