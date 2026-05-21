using System.ComponentModel.DataAnnotations;

namespace LearningPlatform.Application.DTOs.Lessons;

public class CreateLessonContentDto
{
    [Required]
    public string Title { get; set; } = string.Empty;
    [Required]
    public string ContentType { get; set; } = string.Empty; // text, video, audio, image
    [Required]
    public string Content { get; set; } = string.Empty;
    public int Order { get; set; }
}
