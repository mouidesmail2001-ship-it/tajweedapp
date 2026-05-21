using System;

namespace LearningPlatform.Application.DTOs.Units;

public class UnitDto
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int Order { get; set; }
    public bool IsActive { get; set; }
    public int LessonsCount { get; set; }
    public bool IsAccessible { get; set; } = true;
}

