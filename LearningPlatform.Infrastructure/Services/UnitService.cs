using LearningPlatform.Application.DTOs.Units;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Domain.Entities;
using LearningPlatform.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.Infrastructure.Services;

public class UnitService : IUnitService
{
    private readonly ApplicationDbContext _db;
    public UnitService(ApplicationDbContext db)
    {
        _db = db;
    }

    public async Task<IEnumerable<UnitDto>> GetUnitsAsync()
    {
        return await _db.Units
            .Select(u => new UnitDto
            {
                Id = u.Id,
                Title = u.Title,
                Description = u.Description,
                Order = u.Order,
                IsActive = u.IsActive,
                LessonsCount = u.Lessons.Count,
                IsAccessible = true
            })
            .OrderBy(u => u.Order)
            .ToListAsync();
    }

    public async Task<IEnumerable<UnitDto>> GetUnitsForStudentAsync(string userId)
    {
        var units = await _db.Units
            .Where(u => u.IsActive)
            .OrderBy(u => u.Order)
            .ToListAsync();

        var progress = await _db.StudentProgress
            .Where(sp => sp.StudentId == userId)
            .ToListAsync();

        var result = new List<UnitDto>();
        for (int i = 0; i < units.Count; i++)
        {
            var u = units[i];
            bool isAccessible = false;

            if (i == 0)
            {
                isAccessible = true;
            }
            else
            {
                var prevUnit = units[i - 1];
                var prevProgress = progress.FirstOrDefault(p => p.UnitId == prevUnit.Id);
                if (prevProgress != null && prevProgress.Status == "Completed")
                {
                    isAccessible = true;
                }
            }

            result.Add(new UnitDto
            {
                Id = u.Id,
                Title = u.Title,
                Description = u.Description,
                Order = u.Order,
                IsActive = u.IsActive,
                LessonsCount = await _db.Lessons.CountAsync(l => l.UnitId == u.Id && l.IsPublished),
                IsAccessible = isAccessible
            });
        }
        return result;
    }

    public async Task<UnitDto> CreateUnitAsync(CreateUnitDto dto)
    {
        var unit = new Unit
        {
            Id = Guid.NewGuid(),
            Title = dto.Title,
            Description = dto.Description,
            Order = dto.Order,
            IsActive = true
        };
        _db.Units.Add(unit);
        await _db.SaveChangesAsync();
        return await MapAsync(unit.Id);
    }

    public async Task<UnitDto> UpdateUnitAsync(Guid id, CreateUnitDto dto)
    {
        var unit = await _db.Units.FindAsync(id);
        if (unit == null) throw new KeyNotFoundException("Unit not found");
        unit.Title = dto.Title;
        unit.Description = dto.Description;
        unit.Order = dto.Order;
        await _db.SaveChangesAsync();
        return await MapAsync(unit.Id);
    }

    public async Task<bool> DeleteUnitAsync(Guid id)
    {
        var unit = await _db.Units.Include(u => u.Lessons).FirstOrDefaultAsync(u => u.Id == id);
        if (unit == null) return false;
        _db.Units.Remove(unit);
        await _db.SaveChangesAsync();
        return true;
    }

    private async Task<UnitDto> MapAsync(Guid id)
    {
        var u = await _db.Units.Include(x => x.Lessons).FirstAsync(x => x.Id == id);
        return new UnitDto
        {
            Id = u.Id,
            Title = u.Title,
            Description = u.Description,
            Order = u.Order,
            IsActive = u.IsActive,
            LessonsCount = u.Lessons.Count,
            IsAccessible = true
        };
    }
}

