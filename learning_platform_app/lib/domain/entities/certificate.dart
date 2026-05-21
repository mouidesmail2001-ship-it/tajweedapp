class Certificate {
  final String id;
  final String unitId;
  final String title;
  final DateTime issuedAt;
  final String? downloadUrl;

  Certificate({
    required this.id,
    required this.unitId,
    required this.title,
    required this.issuedAt,
    this.downloadUrl,
  });

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      id: json['id'].toString(),
      unitId: json['unitId'].toString(),
      title: json['title']?.toString() ?? '',
      issuedAt: DateTime.parse(json['issuedAt']),
      downloadUrl: json['downloadUrl']?.toString(),
    );
  }
}

