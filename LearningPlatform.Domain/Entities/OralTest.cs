using System;

namespace LearningPlatform.Domain.Entities;

public class OralTest
{
    public Guid Id { get; set; }
    public string VerseText { get; set; } = string.Empty;
    public string SuraName { get; set; } = string.Empty;
    public int VerseNumber { get; set; }
    public Guid? LessonId { get; set; }
    public Lesson? Lesson { get; set; }
    public Guid? UnitId { get; set; }
    public Unit? Unit { get; set; }
    public bool IsActive { get; set; } = true;
    public string? ReferenceAudioUrl { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
