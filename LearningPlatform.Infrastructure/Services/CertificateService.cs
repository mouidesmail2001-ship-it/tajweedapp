using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Analytics;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.Infrastructure.Services;

public class CertificateService : ICertificateService
{
    private readonly ApplicationDbContext _db;
    public CertificateService(ApplicationDbContext db) { _db = db; }

    public async Task<IEnumerable<CertificateDto>> GetMyCertificatesAsync(string userId)
    {
        return await _db.Certificates
            .Where(c => c.StudentId == userId)
            .OrderByDescending(c => c.IssuedAt)
            .Select(c => new CertificateDto
            {
                Id = c.Id,
                UnitId = c.UnitId,
                Title = c.Title,
                IssuedAt = c.IssuedAt,
                DownloadUrl = c.DownloadUrl
            })
            .ToListAsync();
    }
}

