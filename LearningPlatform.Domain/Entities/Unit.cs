using System;
using System.Collections.Generic;

namespace LearningPlatform.Domain.Entities;

public class Unit
{
    public Guid Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int Order { get; set; }
    public bool IsActive { get; set; } = true;
    public ICollection<Lesson> Lessons { get; set; } = new List<Lesson>();
}

