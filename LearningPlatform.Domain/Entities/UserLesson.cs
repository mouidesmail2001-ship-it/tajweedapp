using System;

namespace LearningPlatform.Domain.Entities;

public class UserLesson
{
    public string UserId { get; set; } = string.Empty;
    public User User { get; set; } = default!;
    
    public Guid LessonId { get; set; }
    public Lesson Lesson { get; set; } = default!;
    
    public bool IsCompleted { get; set; }
    public DateTime? CompletedAt { get; set; }
}
