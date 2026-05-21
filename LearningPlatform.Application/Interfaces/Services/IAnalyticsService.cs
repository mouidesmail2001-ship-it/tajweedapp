using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Analytics;

namespace LearningPlatform.Application.Interfaces.Services;

public interface IAnalyticsService
{
    Task<IEnumerable<StudentProgressDto>> GetMyProgressAsync(string userId);
    Task<IEnumerable<LearningActivityDto>> GetMyActivitiesAsync(string userId, DateTime? since);
    Task<IEnumerable<StudentProgressDto>> GetAllProgressAsync(Guid? unitId);
    Task<IEnumerable<LearningActivityDto>> GetActivitiesAsync(DateTime? since);
}
