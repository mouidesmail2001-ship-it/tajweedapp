using System;

namespace LearningPlatform.Domain.Entities;

public class LearningActivity
{
    public Guid Id { get; set; }
    public string StudentId { get; set; } = string.Empty;
    public User Student { get; set; } = default!;
    public string ActivityType { get; set; } = string.Empty; // LessonCompleted, QuizCompleted
    public Guid EntityId { get; set; }
    public string EntityName { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public string? Details { get; set; }
}

