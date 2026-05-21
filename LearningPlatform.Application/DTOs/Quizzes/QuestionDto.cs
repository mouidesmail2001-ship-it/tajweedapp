using System;
using System.Collections.Generic;

namespace LearningPlatform.Application.DTOs.Quizzes;

public class QuestionDto
{
    public Guid Id { get; set; }
    public Guid QuizId { get; set; }
    public string QuestionText { get; set; } = string.Empty;
    public List<QuestionOptionDto> Options { get; set; } = new();
    public int CorrectAnswerIndex { get; set; }
    public int Points { get; set; }
}
