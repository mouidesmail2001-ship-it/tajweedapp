using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Quizzes;

namespace LearningPlatform.Application.Interfaces.Services;

public interface IQuizService
{
    // Admin
    Task<IEnumerable<QuizDto>> GetQuizzesByLessonAsync(Guid lessonId);
    Task<QuizDto> CreateQuizAsync(CreateQuizDto dto);
    Task<QuizDto> UpdateQuizAsync(Guid id, CreateQuizDto dto);
    Task<bool> DeleteQuizAsync(Guid id);
    Task<IEnumerable<QuestionDto>> GetQuestionsAsync(Guid quizId);
    Task<QuestionDto> CreateQuestionAsync(QuestionDto dto);
    Task<QuestionDto> UpdateQuestionAsync(Guid id, QuestionDto dto);
    Task<bool> DeleteQuestionAsync(Guid id);

    // Student
    Task<IEnumerable<QuizDto>> GetAvailableQuizzesAsync(Guid lessonId, string userId);
    Task<StartQuizResponse> StartAttemptAsync(Guid quizId, string userId);
    Task<int> SubmitAttemptAsync(SubmitQuizRequest request, string userId);
    Task<IEnumerable<QuizDto>> GetMyAttemptsAsync(string userId);
}
