using System;

namespace LearningPlatform.Application.DTOs.Units;

public class CreateUnitDto
{
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int Order { get; set; }
}

