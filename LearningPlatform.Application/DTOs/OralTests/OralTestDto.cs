using System;

namespace LearningPlatform.Application.DTOs.OralTests;

public class OralTestDto
{
    public Guid Id { get; set; }
    public string VerseText { get; set; } = string.Empty;
    public string SuraName { get; set; } = string.Empty;
    public int VerseNumber { get; set; }
    public Guid? LessonId { get; set; }
    public Guid? UnitId { get; set; }
    public bool IsActive { get; set; }
    public string? ReferenceAudioUrl { get; set; }
    public DateTime CreatedAt { get; set; }
}
