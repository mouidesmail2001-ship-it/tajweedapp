using System;

namespace LearningPlatform.Application.DTOs.Lessons;

public class LessonDetailDto
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int Order { get; set; }
    public bool IsPublished { get; set; }
    public Guid UnitId { get; set; }
    public List<LessonContentDto> Contents { get; set; } = new();
}
