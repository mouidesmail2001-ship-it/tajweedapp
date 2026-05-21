using System;
using System.Collections.Generic;

namespace LearningPlatform.Application.DTOs.Quizzes;

public class StartQuizResponse
{
    public Guid AttemptId { get; set; }
    public Guid QuizId { get; set; }
    public string Title { get; set; } = string.Empty;
    public List<QuestionDto> Questions { get; set; } = new();
}
