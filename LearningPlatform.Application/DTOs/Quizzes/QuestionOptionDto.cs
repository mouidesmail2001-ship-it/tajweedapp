using System;

namespace LearningPlatform.Application.DTOs.Quizzes;

public class QuestionOptionDto
{
    public string Text { get; set; } = string.Empty;
    public string? AudioUrl { get; set; }
}
