using System;
using System.ComponentModel.DataAnnotations;

namespace LearningPlatform.Application.DTOs.Lessons;

public class CreateLessonDto
{
    [Required]
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int Order { get; set; }
    public bool IsPublished { get; set; }
    [Required]
    public Guid UnitId { get; set; }
    public List<CreateLessonContentDto> Contents { get; set; } = new();
}
