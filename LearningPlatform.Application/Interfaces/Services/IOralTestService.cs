using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.OralTests;

using Microsoft.AspNetCore.Http;

namespace LearningPlatform.Application.Interfaces.Services;

public interface IOralTestService
{
    Task<List<OralTestDto>> GetOralTestsByLessonAsync(Guid lessonId);
    Task<List<OralTestDto>> GetOralTestsByUnitAsync(Guid unitId);
    Task<List<OralTestDto>> GetAvailableOralTestsAsync(Guid? lessonId, Guid? unitId, string userId);
    Task<OralTestDto> CreateOralTestAsync(CreateOralTestDto dto);
    Task<OralTestDto> UpdateOralTestAsync(Guid id, CreateOralTestDto dto);
    Task<bool> DeleteOralTestAsync(Guid id);
    Task<Dictionary<string, object>> SubmitOralAttemptAsync(Guid oralTestId, string userId, IFormFile file, string? transcript, string? segmentsJson);
     Task<string> UploadReferenceAudioAsync(IFormFile file);
     Task<Dictionary<string, object>> UploadSegmentTemplateAsync(Guid oralTestId, int index, bool isCorrect, string note, IFormFile file);
     Task<IEnumerable<object>> GetSegmentTemplatesAsync(Guid oralTestId);
     Task<bool> DeleteSegmentTemplateAsync(Guid id);
}
