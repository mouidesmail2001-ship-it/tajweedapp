using LearningPlatform.Application.DTOs.Lessons;

namespace LearningPlatform.Application.Interfaces.Services;

public interface ILessonService
{
    // Admin
    Task<IEnumerable<LessonDto>> GetLessonsByUnitAsync(Guid unitId);
    Task<LessonDetailDto> GetLessonByIdAsync(Guid id);
    Task<LessonDto> CreateLessonAsync(CreateLessonDto dto);
    Task<LessonDto> UpdateLessonAsync(Guid id, CreateLessonDto dto);
    Task<bool> DeleteLessonAsync(Guid id);
    Task<bool> TogglePublishStatusAsync(Guid id);

    // Student
    Task<IEnumerable<LessonDto>> GetPublishedLessonsByUnitAsync(Guid unitId);
    Task<IEnumerable<LessonDto>> GetAccessibleLessonsByUnitAsync(Guid unitId, string userId);
    Task<LessonDetailDto> GetStudentLessonByIdAsync(Guid id, string userId);
    Task<bool> MarkLessonAsCompletedAsync(Guid id, string userId);
}
