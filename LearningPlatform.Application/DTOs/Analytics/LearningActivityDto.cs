using System;

namespace LearningPlatform.Application.DTOs.Analytics;

public class LearningActivityDto
{
    public string ActivityType { get; set; } = string.Empty;
    public Guid EntityId { get; set; }
    public string EntityName { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; }
    public string? Details { get; set; }
}

