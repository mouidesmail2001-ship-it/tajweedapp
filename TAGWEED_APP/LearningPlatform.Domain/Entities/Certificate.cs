using System;

namespace LearningPlatform.Domain.Entities;

public class Certificate
{
    public Guid Id { get; set; }
    public string StudentId { get; set; } = string.Empty;
    public User Student { get; set; } = default!;
    public Guid UnitId { get; set; }
    public Unit Unit { get; set; } = default!;
    public string Title { get; set; } = string.Empty;
    public DateTime IssuedAt { get; set; } = DateTime.UtcNow;
    public string? DownloadUrl { get; set; }
}

