using System;
using System.Collections.Generic;

namespace LearningPlatform.Domain.Entities;

public class QuizAttempt
{
    public Guid Id { get; set; }
    public Guid QuizId { get; set; }
    public Quiz Quiz { get; set; } = default!;
    public string StudentId { get; set; } = string.Empty;
    public User Student { get; set; } = default!;
    public int Score { get; set; }
    public string Status { get; set; } = "Started"; // Started, Submitted, Graded
    public DateTime? CompletedAt { get; set; }
    public ICollection<StudentAnswer> Answers { get; set; } = new List<StudentAnswer>();
}
