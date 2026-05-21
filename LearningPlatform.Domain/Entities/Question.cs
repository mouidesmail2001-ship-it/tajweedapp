using System;

namespace LearningPlatform.Domain.Entities;

public class Question
{
    public Guid Id { get; set; }
    public Guid QuizId { get; set; }
    public Quiz Quiz { get; set; } = default!;
    public string QuestionText { get; set; } = string.Empty;
    public string OptionsJson { get; set; } = "[]"; // JSON array of options
    public int CorrectAnswerIndex { get; set; }
    public int Points { get; set; } = 1;
}
