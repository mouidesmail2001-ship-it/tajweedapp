using System;

namespace LearningPlatform.Domain.Entities;

public class OralTestAttempt
{
    public Guid Id { get; set; }
    public Guid OralTestId { get; set; }
    public OralTest OralTest { get; set; } = default!;
    public string StudentId { get; set; } = string.Empty;
    public User Student { get; set; } = default!;
    public string AudioFilePath { get; set; } = string.Empty;
    public double? Score { get; set; }
    public string? Feedback { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
