using System;
using System.Collections.Generic;

namespace LearningPlatform.Domain.Entities;

public class Quiz
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public Guid LessonId { get; set; }
    public Lesson Lesson { get; set; } = default!;// minutes
    public int PassingScore { get; set; }
    public bool IsActive { get; set; } = true;
    public int MaxAttempts { get; set; } = 3;
    public ICollection<Question> Questions { get; set; } = new List<Question>();
}
