using System;

namespace LearningPlatform.Application.DTOs.Analytics;

public class StudentProgressDto
{
    public Guid Id { get; set; }
    public string StudentId { get; set; } = string.Empty;
    public Guid UnitId { get; set; }
    public string UnitTitle { get; set; } = string.Empty;
    public int CompletedLessonsCount { get; set; }
    public int TotalLessonsCount { get; set; }
    public int ProgressPercentage { get; set; }
    public DateTime? LastActivityDate { get; set; }
    public string Status { get; set; } = string.Empty;
}

