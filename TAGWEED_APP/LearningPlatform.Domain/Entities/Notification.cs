using System;

namespace LearningPlatform.Domain.Entities;

public class Notification
{
    public Guid Id { get; set; }
    public string? RecipientId { get; set; }
    public User? Recipient { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string Type { get; set; } = "General";
    public bool IsRead { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

