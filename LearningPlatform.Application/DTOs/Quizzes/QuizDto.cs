using System;

namespace LearningPlatform.Application.DTOs.Quizzes;

public class QuizDto
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public Guid LessonId { get; set; }
    public int PassingScore { get; set; }
    public bool IsActive { get; set; }
    public int MaxAttempts { get; set; }
}
