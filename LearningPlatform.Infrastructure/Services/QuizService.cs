using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.Json;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Quizzes;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Domain.Entities;
using LearningPlatform.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.Infrastructure.Services;

public class QuizService : IQuizService
{
    private readonly ApplicationDbContext _db;
    private readonly ILessonService _lessonService;
    public QuizService(ApplicationDbContext db, ILessonService lessonService) 
    { 
        _db = db; 
        _lessonService = lessonService;
    }

    public async Task<IEnumerable<QuizDto>> GetQuizzesByLessonAsync(Guid lessonId)
    {
        return await _db.Quizzes.Where(q => q.LessonId == lessonId)
            .Select(q => new QuizDto
            {
                Id = q.Id,
                Title = q.Title,
                Description = q.Description,
                LessonId = q.LessonId,
                PassingScore = q.PassingScore,
                IsActive = q.IsActive,
                MaxAttempts = q.MaxAttempts
            }).ToListAsync();
    }

    public async Task<QuizDto> CreateQuizAsync(CreateQuizDto dto)
    {
        var lessonExists = await _db.Lessons.AnyAsync(l => l.Id == dto.LessonId);
        if (!lessonExists) throw new KeyNotFoundException("Lesson not found");
        var q = new Quiz
        {
            Id = Guid.NewGuid(),
            Title = dto.Title,
            Description = dto.Description,
            LessonId = dto.LessonId,
            PassingScore = dto.PassingScore,
            IsActive = dto.IsActive,
            MaxAttempts = dto.MaxAttempts
        };
        _db.Quizzes.Add(q);
        await _db.SaveChangesAsync();
        return Map(q);
    }

    public async Task<QuizDto> UpdateQuizAsync(Guid id, CreateQuizDto dto)
    {
        var q = await _db.Quizzes.FindAsync(id) ?? throw new KeyNotFoundException();
        q.Title = dto.Title;
        q.Description = dto.Description;
        q.PassingScore = dto.PassingScore;
        q.IsActive = dto.IsActive;
        q.MaxAttempts = dto.MaxAttempts;
        await _db.SaveChangesAsync();
        return Map(q);
    }

    public async Task<bool> DeleteQuizAsync(Guid id)
    {
        var q = await _db.Quizzes.FindAsync(id);
        if (q == null) return false;
        _db.Quizzes.Remove(q);
        await _db.SaveChangesAsync();
        return true;
    }

    public async Task<IEnumerable<QuestionDto>> GetQuestionsAsync(Guid quizId)
    {
        return await _db.Questions.Where(x => x.QuizId == quizId)
            .Select(x => MapQuestionDto(x)).ToListAsync();
    }

    public async Task<QuestionDto> CreateQuestionAsync(QuestionDto dto)
    {
        var q = new Question
        {
            Id = Guid.NewGuid(),
            QuizId = dto.QuizId,
            QuestionText = dto.QuestionText,
            OptionsJson = JsonSerializer.Serialize(dto.Options),
            CorrectAnswerIndex = dto.CorrectAnswerIndex,
            Points = dto.Points
        };
        _db.Questions.Add(q);
        await _db.SaveChangesAsync();
        return Map(q);
    }

    public async Task<QuestionDto> UpdateQuestionAsync(Guid id, QuestionDto dto)
    {
        var q = await _db.Questions.FindAsync(id) ?? throw new KeyNotFoundException();
        q.QuestionText = dto.QuestionText;
        q.OptionsJson = JsonSerializer.Serialize(dto.Options);
        q.CorrectAnswerIndex = dto.CorrectAnswerIndex;
        q.Points = dto.Points;
        await _db.SaveChangesAsync();
        return Map(q);
    }

    public async Task<bool> DeleteQuestionAsync(Guid id)
    {
        var q = await _db.Questions.FindAsync(id);
        if (q == null) return false;
        _db.Questions.Remove(q);
        await _db.SaveChangesAsync();
        return true;
    }

    public async Task<IEnumerable<QuizDto>> GetAvailableQuizzesAsync(Guid lessonId, string userId)
    {
        return await _db.Quizzes
            .Where(q => q.LessonId == lessonId && q.IsActive)
            .Select(q => new QuizDto
            {
                Id = q.Id,
                Title = q.Title,
                Description = q.Description,
                LessonId = q.LessonId,
                PassingScore = q.PassingScore,
                IsActive = q.IsActive,
                MaxAttempts = q.MaxAttempts
            }).ToListAsync();
    }

    public async Task<StartQuizResponse> StartAttemptAsync(Guid quizId, string userId)
    {
        var quiz = await _db.Quizzes.Include(q => q.Questions).FirstOrDefaultAsync(q => q.Id == quizId);
        if (quiz == null || !quiz.IsActive) throw new InvalidOperationException("Quiz not available");

        var attemptsCount = await _db.QuizAttempts.CountAsync(a => a.QuizId == quizId && a.StudentId == userId);
        if (attemptsCount >= 3) throw new InvalidOperationException("Max attempts reached");

        var attempt = new QuizAttempt
        {
            Id = Guid.NewGuid(),
            QuizId = quizId,
            StudentId = userId,
            Status = "Started"
        };
        _db.QuizAttempts.Add(attempt);
        await _db.SaveChangesAsync();

        return new StartQuizResponse
        {
            AttemptId = attempt.Id,
            QuizId = quiz.Id,
            Title = quiz.Title,
            Questions = quiz.Questions.Select(MapQuestionDto).ToList()
        };
    }

    public async Task<int> SubmitAttemptAsync(SubmitQuizRequest request, string userId)
    {
        var attempt = await _db.QuizAttempts.Include(a => a.Quiz).FirstOrDefaultAsync(a => a.Id == request.AttemptId);
        if (attempt == null || attempt.StudentId != userId) throw new UnauthorizedAccessException();
        if (attempt.Status != "Started") throw new InvalidOperationException("Already submitted");

        var questions = await _db.Questions.Where(q => q.QuizId == attempt.QuizId).ToListAsync();
        var qMap = questions.ToDictionary(q => q.Id, q => q);
        var score = 0;

        foreach (var ans in request.Answers)
        {
            if (!qMap.TryGetValue(ans.QuestionId, out var q)) continue;
            var isCorrect = ans.SelectedAnswerIndex == q.CorrectAnswerIndex;
            if (isCorrect) score += q.Points;
            _db.StudentAnswers.Add(new StudentAnswer
            {
                Id = Guid.NewGuid(),
                AttemptId = attempt.Id,
                QuestionId = q.Id,
                SelectedAnswerIndex = ans.SelectedAnswerIndex,
                IsCorrect = isCorrect
            });
        }

        attempt.Score = score;
        attempt.Status = "Graded";
        attempt.CompletedAt = DateTime.UtcNow;

        var totalPoints = questions.Sum(q => q.Points);
        var percent = totalPoints > 0 ? (int)Math.Round((score * 100.0) / totalPoints) : 0;
        if (percent >= attempt.Quiz.PassingScore)
        {
            await _lessonService.MarkLessonAsCompletedAsync(attempt.Quiz.LessonId, userId);
        }

        _db.LearningActivities.Add(new LearningActivity
        {
            Id = Guid.NewGuid(),
            StudentId = userId,
            ActivityType = "QuizCompleted",
            EntityId = attempt.QuizId,
            EntityName = attempt.Quiz.Title,
            CreatedAt = DateTime.UtcNow,
            Details = $"Quiz '{attempt.Quiz.Title}' graded with score {score}"
        });

        await _db.SaveChangesAsync();
        return score;
    }

    public async Task<IEnumerable<QuizDto>> GetMyAttemptsAsync(string userId)
    {
        return await _db.QuizAttempts
            .Where(a => a.StudentId == userId)
            .Include(a => a.Quiz)
            .Select(a => Map(a.Quiz))
            .ToListAsync();
    }

    private static QuizDto Map(Quiz q) => new QuizDto
    {
        Id = q.Id,
        Title = q.Title,
        Description = q.Description,
        LessonId = q.LessonId,
        PassingScore = q.PassingScore,
        IsActive = q.IsActive,
        MaxAttempts = q.MaxAttempts
    };

    private static QuizDto MapQuizDto(Quiz q) => Map(q);

    private static QuestionDto MapQuestionDto(Question x)
    {
        var options = new List<QuestionOptionDto>();
        try
        {
            // Try modern format: List<QuestionOptionDto>
            options = JsonSerializer.Deserialize<List<QuestionOptionDto>>(x.OptionsJson) ?? new List<QuestionOptionDto>();
        }
        catch
        {
            try
            {
                // Fallback to legacy format: List<string>
                var legacy = JsonSerializer.Deserialize<List<string>>(x.OptionsJson);
                if (legacy != null)
                {
                    options = legacy.Select(s => new QuestionOptionDto { Text = s }).ToList();
                }
            }
            catch { options = new List<QuestionOptionDto>(); }
        }
        return new QuestionDto
        {
            Id = x.Id,
            QuizId = x.QuizId,
            QuestionText = x.QuestionText,
            Options = options,
            CorrectAnswerIndex = x.CorrectAnswerIndex,
            Points = x.Points
        };
    }

    private static QuestionDto Map(Question x) => MapQuestionDto(x);
}
