using System;

namespace LearningPlatform.Domain.Entities;

public class StudentProgress
{
    public Guid Id { get; set; }
    public string StudentId { get; set; } = string.Empty;
    public User Student { get; set; } = default!;
    public Guid UnitId { get; set; }
    public Unit Unit { get; set; } = default!;
    public int CompletedLessonsCount { get; set; }
    public int TotalLessonsCount { get; set; }
    public int ProgressPercentage { get; set; }
    public DateTime? LastActivityDate { get; set; }
    public string Status { get; set; } = "Not Started"; // Not Started, In Progress, Completed
}

