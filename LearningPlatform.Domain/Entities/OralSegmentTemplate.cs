using System;

namespace LearningPlatform.Domain.Entities;

public class OralSegmentTemplate
{
    public Guid Id { get; set; }
    public Guid OralTestId { get; set; }
    public int SegmentIndex { get; set; }
    public bool IsCorrect { get; set; }
    public string Note { get; set; } = string.Empty;
    public string AudioFilePath { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
