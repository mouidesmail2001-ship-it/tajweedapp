using System;

namespace LearningPlatform.Application.DTOs.Quizzes;

public class CreateQuizDto
{
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public Guid LessonId { get; set; }
    public int PassingScore { get; set; }
    public bool IsActive { get; set; } = true;
    public int MaxAttempts { get; set; } = 3;
}
