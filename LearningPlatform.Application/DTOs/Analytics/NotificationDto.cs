using System;

namespace LearningPlatform.Application.DTOs.Analytics;

public class NotificationDto
{
    public Guid Id { get; set; }
    public string? RecipientId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string Type { get; set; } = "General";
    public bool IsRead { get; set; }
    public DateTime CreatedAt { get; set; }
}

