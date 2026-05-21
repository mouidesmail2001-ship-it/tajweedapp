class SubmitAnswerItem {
  final String questionId;
  final int selectedAnswerIndex;

  SubmitAnswerItem({
    required this.questionId,
    required this.selectedAnswerIndex,
  });

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'selectedAnswerIndex': selectedAnswerIndex,
    };
  }
}
