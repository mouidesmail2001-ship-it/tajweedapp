using System;
using System.Collections.Generic;

namespace LearningPlatform.Application.DTOs.Quizzes;

public class SubmitQuizRequest
{
    public Guid AttemptId { get; set; }
    public List<SubmitAnswerItem> Answers { get; set; } = new();
}

public class SubmitAnswerItem
{
    public Guid QuestionId { get; set; }
    public int SelectedAnswerIndex { get; set; }
}
