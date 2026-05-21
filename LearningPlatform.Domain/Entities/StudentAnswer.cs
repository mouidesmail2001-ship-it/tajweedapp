using System;

namespace LearningPlatform.Domain.Entities;

public class StudentAnswer
{
    public Guid Id { get; set; }
    public Guid AttemptId { get; set; }
    public QuizAttempt Attempt { get; set; } = default!;
    public Guid QuestionId { get; set; }
    public Question Question { get; set; } = default!;
    public int SelectedAnswerIndex { get; set; }
    public bool IsCorrect { get; set; }
}
