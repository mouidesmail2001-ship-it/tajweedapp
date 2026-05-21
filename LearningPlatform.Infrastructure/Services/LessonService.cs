using LearningPlatform.Application.DTOs.Lessons;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Domain.Entities;
using LearningPlatform.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.Infrastructure.Services;

public class LessonService : ILessonService
{
    private readonly ApplicationDbContext _db;

    public LessonService(ApplicationDbContext db)
    {
        _db = db;
    }

    public async Task<IEnumerable<LessonDto>> GetLessonsByUnitAsync(Guid unitId)
    {
        return await _db.Lessons
            .Where(l => l.UnitId == unitId)
            .OrderBy(l => l.Order)
            .Select(l => new LessonDto
            {
                Id = l.Id,
                Title = l.Title,
                Description = l.Description,
                Order = l.Order,
                IsPublished = l.IsPublished,
                UnitId = l.UnitId
            })
            .ToListAsync();
    }

    public async Task<LessonDetailDto> GetLessonByIdAsync(Guid id)
    {
        var lesson = await _db.Lessons
            .Include(l => l.LessonContents)
            .FirstOrDefaultAsync(l => l.Id == id);

        if (lesson == null) throw new KeyNotFoundException("Lesson not found");

        return new LessonDetailDto
        {
            Id = lesson.Id,
            Title = lesson.Title,
            Description = lesson.Description,
            Order = lesson.Order,
            IsPublished = lesson.IsPublished,
            UnitId = lesson.UnitId,
            Contents = lesson.LessonContents.Select(c => new LessonContentDto
            {
                Id = c.Id,
                Title = c.Title,
                ContentType = c.ContentType,
                Content = c.Content,
                Order = c.Order
            }).OrderBy(c => c.Order).ToList()
        };
    }

    public async Task<LessonDto> CreateLessonAsync(CreateLessonDto dto)
    {
        var lesson = new Lesson
        {
            Id = Guid.NewGuid(),
            Title = dto.Title,
            Description = dto.Description,
            Order = dto.Order,
            IsPublished = dto.IsPublished,
            UnitId = dto.UnitId
        };

        if (dto.Contents != null && dto.Contents.Any())
        {
            foreach (var contentDto in dto.Contents)
            {
                lesson.LessonContents.Add(new LessonContent
                {
                    Id = Guid.NewGuid(),
                    Title = contentDto.Title,
                    ContentType = contentDto.ContentType,
                    Content = contentDto.Content,
                    Order = contentDto.Order,
                    LessonId = lesson.Id
                });
            }
        }

        _db.Lessons.Add(lesson);
        await _db.SaveChangesAsync();

        return new LessonDto
        {
            Id = lesson.Id,
            Title = lesson.Title,
            Description = lesson.Description,
            Order = lesson.Order,
            IsPublished = lesson.IsPublished,
            UnitId = lesson.UnitId
        };
    }

    public async Task<LessonDto> UpdateLessonAsync(Guid id, CreateLessonDto dto)
    {
        var lesson = await _db.Lessons
            .Include(l => l.LessonContents)
            .FirstOrDefaultAsync(l => l.Id == id);

        if (lesson == null) throw new KeyNotFoundException("Lesson not found");

        lesson.Title = dto.Title;
        lesson.Description = dto.Description;
        lesson.Order = dto.Order;
        lesson.IsPublished = dto.IsPublished;
        
        // If contents are provided, replace them
        if (dto.Contents != null)
        {
             _db.LessonContents.RemoveRange(lesson.LessonContents);
             foreach(var c in dto.Contents)
             {
                 _db.LessonContents.Add(new LessonContent
                 {
                     Id = Guid.NewGuid(),
                     Title = c.Title,
                     ContentType = c.ContentType,
                     Content = c.Content,
                     Order = c.Order,
                     LessonId = lesson.Id
                 });
             }
        }

        await _db.SaveChangesAsync();

        return new LessonDto
        {
            Id = lesson.Id,
            Title = lesson.Title,
            Description = lesson.Description,
            Order = lesson.Order,
            IsPublished = lesson.IsPublished,
            UnitId = lesson.UnitId
        };
    }

    public async Task<bool> DeleteLessonAsync(Guid id)
    {
        var lesson = await _db.Lessons.FindAsync(id);
        if (lesson == null) return false;

        _db.Lessons.Remove(lesson);
        await _db.SaveChangesAsync();
        return true;
    }

    public async Task<bool> TogglePublishStatusAsync(Guid id)
    {
        var lesson = await _db.Lessons.FindAsync(id);
        if (lesson == null) return false;

        lesson.IsPublished = !lesson.IsPublished;
        await _db.SaveChangesAsync();
        return true;
    }

    public async Task<IEnumerable<LessonDto>> GetPublishedLessonsByUnitAsync(Guid unitId)
    {
        return await _db.Lessons
            .Where(l => l.UnitId == unitId && l.IsPublished)
            .OrderBy(l => l.Order)
            .Select(l => new LessonDto
            {
                Id = l.Id,
                Title = l.Title,
                Description = l.Description,
                Order = l.Order,
                IsPublished = l.IsPublished,
                UnitId = l.UnitId
            })
            .ToListAsync();
    }

    public async Task<IEnumerable<LessonDto>> GetAccessibleLessonsByUnitAsync(Guid unitId, string userId)
    {
        var lessons = await _db.Lessons
            .Where(l => l.UnitId == unitId && l.IsPublished)
            .OrderBy(l => l.Order)
            .ToListAsync();

        var result = new List<LessonDto>();
        for (int i = 0; i < lessons.Count; i++)
        {
            var cur = lessons[i];
            if (i == 0)
            {
                result.Add(new LessonDto
                {
                    Id = cur.Id,
                    Title = cur.Title,
                    Description = cur.Description,
                    Order = cur.Order,
                    IsPublished = cur.IsPublished,
                    UnitId = cur.UnitId
                });
                continue;
            }
            var prev = lessons[i - 1];

            var quiz = await _db.Quizzes.FirstOrDefaultAsync(q => q.LessonId == prev.Id && q.IsActive);
            if (quiz != null)
            {
                var totalPoints = await _db.Questions.Where(q => q.QuizId == quiz.Id).SumAsync(q => q.Points);
                if (totalPoints <= 0) break;
                var prevScores = await _db.QuizAttempts
                    .Where(a => a.QuizId == quiz.Id && a.StudentId == userId && a.Status == "Graded")
                    .Select(a => a.Score)
                    .ToListAsync();
                var passedPrev = prevScores.Any(s => (s * 100.0 / totalPoints) >= quiz.PassingScore);
                if (!passedPrev) break;
            }
            // If there is no quiz, allow access to the next lesson

            result.Add(new LessonDto
            {
                Id = cur.Id,
                Title = cur.Title,
                Description = cur.Description,
                Order = cur.Order,
                IsPublished = cur.IsPublished,
                UnitId = cur.UnitId
            });
        }

        return result;
    }

    public async Task<LessonDetailDto> GetStudentLessonByIdAsync(Guid id, string userId)
    {
        var lesson = await _db.Lessons
            .Include(l => l.LessonContents)
            .FirstOrDefaultAsync(l => l.Id == id && l.IsPublished);

        if (lesson == null) throw new KeyNotFoundException("Lesson not found or not published");

        var ordered = await _db.Lessons
            .Where(l => l.UnitId == lesson.UnitId && l.IsPublished)
            .OrderBy(l => l.Order)
            .Select(l => l.Id)
            .ToListAsync();
        var index = ordered.FindIndex(x => x == lesson.Id);
        if (index > 0)
        {
            var prevId = ordered[index - 1];
            var quizPrev = await _db.Quizzes.FirstOrDefaultAsync(q => q.LessonId == prevId && q.IsActive);
            if (quizPrev != null)
            {
                var totalPrevPoints = await _db.Questions.Where(q => q.QuizId == quizPrev.Id).SumAsync(q => q.Points);
                if (totalPrevPoints <= 0) throw new InvalidOperationException("Prerequisites not met");
                var prevScores = await _db.QuizAttempts
                    .Where(a => a.QuizId == quizPrev.Id && a.StudentId == userId && a.Status == "Graded")
                    .Select(a => a.Score)
                    .ToListAsync();
                var passedPrev = prevScores.Any(s => (s * 100.0 / totalPrevPoints) >= quizPrev.PassingScore);
                if (!passedPrev) throw new InvalidOperationException("Prerequisites not met");
            }
            // If there is no quiz, allow access to the lesson
        }

        return new LessonDetailDto
        {
            Id = lesson.Id,
            Title = lesson.Title,
            Description = lesson.Description,
            Order = lesson.Order,
            IsPublished = lesson.IsPublished,
            UnitId = lesson.UnitId,
            Contents = lesson.LessonContents.Select(c => new LessonContentDto
            {
                Id = c.Id,
                Title = c.Title,
                ContentType = c.ContentType,
                Content = c.Content,
                Order = c.Order
            }).OrderBy(c => c.Order).ToList()
        };
    }

    public async Task<bool> MarkLessonAsCompletedAsync(Guid id, string userId)
    {
        var lesson = await _db.Lessons.FindAsync(id);
        if (lesson == null) return false;

        var userLesson = await _db.UserLessons.FindAsync(userId, id);
        if (userLesson == null)
        {
            userLesson = new UserLesson
            {
                UserId = userId,
                LessonId = id,
                IsCompleted = true,
                CompletedAt = DateTime.UtcNow
            };
            _db.UserLessons.Add(userLesson);
        }
        else
        {
            userLesson.IsCompleted = true;
            userLesson.CompletedAt = DateTime.UtcNow;
        }

        _db.LearningActivities.Add(new LearningActivity
        {
            Id = Guid.NewGuid(),
            StudentId = userId,
            ActivityType = "LessonCompleted",
            EntityId = lesson.Id,
            EntityName = lesson.Title,
            CreatedAt = DateTime.UtcNow,
            Details = $"Lesson {lesson.Title} completed"
        });

        await UpdateProgressAndCertificateAsync(userId, lesson.UnitId);

        await _db.SaveChangesAsync();
        return true;
    }

    private async Task UpdateProgressAndCertificateAsync(string userId, Guid unitId)
    {
        var total = await _db.Lessons.CountAsync(l => l.UnitId == unitId && l.IsPublished);
        var completed = await _db.UserLessons.CountAsync(ul => ul.UserId == userId &&
            _db.Lessons.Any(l => l.Id == ul.LessonId && l.UnitId == unitId && l.IsPublished) &&
            ul.IsCompleted);

        var percent = total > 0 ? (int)Math.Floor((completed * 100.0) / total) : 0;
        var status = percent == 0 ? "Not Started" : (percent >= 100 ? "Completed" : "In Progress");

        var sp = await _db.StudentProgress.FirstOrDefaultAsync(x => x.StudentId == userId && x.UnitId == unitId);
        if (sp == null)
        {
            sp = new StudentProgress
            {
                Id = Guid.NewGuid(),
                StudentId = userId,
                UnitId = unitId,
                CompletedLessonsCount = completed,
                TotalLessonsCount = total,
                ProgressPercentage = percent,
                LastActivityDate = DateTime.UtcNow,
                Status = status
            };
            _db.StudentProgress.Add(sp);
        }
        else
        {
            sp.CompletedLessonsCount = completed;
            sp.TotalLessonsCount = total;
            sp.ProgressPercentage = percent;
            sp.LastActivityDate = DateTime.UtcNow;
            sp.Status = status;
        }

        if (status == "Completed")
        {
            var unit = await _db.Units.FirstOrDefaultAsync(u => u.Id == unitId);
            var student = await _db.Users.FirstOrDefaultAsync(u => u.Id == userId);
            var exists = await _db.Certificates.AnyAsync(c => c.StudentId == userId && c.UnitId == unitId);
            if (!exists && unit != null)
            {
                _db.Certificates.Add(new Certificate
                {
                    Id = Guid.NewGuid(),
                    StudentId = userId,
                    UnitId = unitId,
                    Title = $"Certificate of Completion - {unit.Title} - {(student != null ? $"{student.FirstName} {student.LastName}" : "Student")}",
                    IssuedAt = DateTime.UtcNow
                });
                _db.LearningActivities.Add(new LearningActivity
                {
                    Id = Guid.NewGuid(),
                    StudentId = userId,
                    ActivityType = "CertificateIssued",
                    EntityId = unitId,
                    EntityName = unit.Title,
                    CreatedAt = DateTime.UtcNow,
                    Details = "Unit completed and certificate issued"
                });
            }
        }
    }
}
