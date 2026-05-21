using System;

namespace LearningPlatform.Domain.Entities;

public class LessonContent
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string ContentType { get; set; } = string.Empty; // text, video, audio, image
    public string Content { get; set; } = string.Empty; // URL or text body
    public int Order { get; set; }
    public Guid LessonId { get; set; }
    public Lesson Lesson { get; set; } = default!;
}
