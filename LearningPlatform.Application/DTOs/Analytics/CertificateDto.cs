using System;

namespace LearningPlatform.Application.DTOs.Analytics;

public class CertificateDto
{
    public Guid Id { get; set; }
    public Guid UnitId { get; set; }
    public string Title { get; set; } = string.Empty;
    public DateTime IssuedAt { get; set; }
    public string? DownloadUrl { get; set; }
}

