class QuestionOption {
  final String text;
  final String? audioUrl;

  QuestionOption({
    required this.text,
    this.audioUrl,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      text: json['text']?.toString() ?? '',
      audioUrl: json['audioUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'audioUrl': audioUrl,
    };
  }
}

class Question {
  final String id;
  final String quizId;
  final String questionText;
  final List<QuestionOption> options;
  final int correctAnswerIndex;
  final int points;

  Question({
    required this.id,
    required this.quizId,
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
    required this.points,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List? ?? [];
    
    // Handle both old string format and new object format
    final opts = rawOptions.map((e) {
      if (e is String) {
        return QuestionOption(text: e);
      } else if (e is Map<String, dynamic>) {
        return QuestionOption.fromJson(e);
      }
      return QuestionOption(text: e?.toString() ?? '');
    }).toList();

    return Question(
      id: json['id']?.toString() ?? '',
      quizId: json['quizId']?.toString() ?? '',
      questionText: json['questionText']?.toString() ?? '',
      options: opts,
      correctAnswerIndex: int.tryParse(json['correctAnswerIndex']?.toString() ?? '0') ?? 0,
      points: int.tryParse(json['points']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quizId': quizId,
      'questionText': questionText,
      'options': options.map((e) => e.toJson()).toList(),
      'correctAnswerIndex': correctAnswerIndex,
      'points': points,
    };
  }
}
