using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Analytics;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.Infrastructure.Services;

public class AnalyticsService : IAnalyticsService
{
    private readonly ApplicationDbContext _db;
    public AnalyticsService(ApplicationDbContext db) { _db = db; }

    public async Task<IEnumerable<StudentProgressDto>> GetMyProgressAsync(string userId)
    {
        return await _db.StudentProgress
            .Include(sp => sp.Unit)
            .Where(sp => sp.StudentId == userId)
            .Select(sp => new StudentProgressDto
            {
                Id = sp.Id,
                StudentId = sp.StudentId,
                UnitId = sp.UnitId,
                UnitTitle = sp.Unit.Title,
                CompletedLessonsCount = sp.CompletedLessonsCount,
                TotalLessonsCount = sp.TotalLessonsCount,
                ProgressPercentage = sp.ProgressPercentage,
                LastActivityDate = sp.LastActivityDate,
                Status = sp.Status
            })
            .OrderByDescending(sp => sp.LastActivityDate)
            .ToListAsync();
    }

    public async Task<IEnumerable<LearningActivityDto>> GetMyActivitiesAsync(string userId, DateTime? since)
    {
        var query = _db.LearningActivities
            .Where(a => a.StudentId == userId);
        if (since.HasValue)
        {
            query = query.Where(a => a.CreatedAt >= since.Value);
        }
        return await query
            .OrderByDescending(a => a.CreatedAt)
            .Select(a => new LearningActivityDto
            {
                ActivityType = a.ActivityType,
                EntityId = a.EntityId,
                EntityName = a.EntityName,
                CreatedAt = a.CreatedAt,
                Details = a.Details
            })
            .ToListAsync();
    }

    public async Task<IEnumerable<StudentProgressDto>> GetAllProgressAsync(Guid? unitId)
    {
        var query = _db.StudentProgress.Include(sp => sp.Unit).AsQueryable();
        if (unitId.HasValue)
        {
            query = query.Where(sp => sp.UnitId == unitId.Value);
        }
        return await query
            .OrderByDescending(sp => sp.LastActivityDate)
            .Select(sp => new StudentProgressDto
            {
                Id = sp.Id,
                StudentId = sp.StudentId,
                UnitId = sp.UnitId,
                UnitTitle = sp.Unit.Title,
                CompletedLessonsCount = sp.CompletedLessonsCount,
                TotalLessonsCount = sp.TotalLessonsCount,
                ProgressPercentage = sp.ProgressPercentage,
                LastActivityDate = sp.LastActivityDate,
                Status = sp.Status
            })
            .ToListAsync();
    }

    public async Task<IEnumerable<LearningActivityDto>> GetActivitiesAsync(DateTime? since)
    {
        var query = _db.LearningActivities.AsQueryable();
        if (since.HasValue)
        {
            query = query.Where(a => a.CreatedAt >= since.Value);
        }
        return await query
            .OrderByDescending(a => a.CreatedAt)
            .Select(a => new LearningActivityDto
            {
                ActivityType = a.ActivityType,
                EntityId = a.EntityId,
                EntityName = a.EntityName,
                CreatedAt = a.CreatedAt,
                Details = a.Details
            })
            .ToListAsync();
    }
}
