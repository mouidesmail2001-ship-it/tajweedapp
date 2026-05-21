using System.Collections.Generic;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Analytics;

namespace LearningPlatform.Application.Interfaces.Services;

public interface ICertificateService
{
    Task<IEnumerable<CertificateDto>> GetMyCertificatesAsync(string userId);
}

