using LearningPlatform.Application.DTOs.Units;

namespace LearningPlatform.Application.Interfaces.Services;

public interface IUnitService
{
    Task<IEnumerable<UnitDto>> GetUnitsAsync();
    Task<IEnumerable<UnitDto>> GetUnitsForStudentAsync(string userId);
    Task<UnitDto> CreateUnitAsync(CreateUnitDto dto);
    Task<UnitDto> UpdateUnitAsync(Guid id, CreateUnitDto dto);
    Task<bool> DeleteUnitAsync(Guid id);
}

