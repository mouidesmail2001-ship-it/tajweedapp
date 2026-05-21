using System;

namespace LearningPlatform.Domain.Entities;

public class Lesson
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int Order { get; set; }
    public bool IsPublished { get; set; }
    public Guid UnitId { get; set; }
    public Unit Unit { get; set; } = default!;
    public ICollection<LessonContent> LessonContents { get; set; } = new List<LessonContent>();
}

