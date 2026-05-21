using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Analytics;

namespace LearningPlatform.Application.Interfaces.Services;

public interface INotificationService
{
    Task<NotificationDto> CreateAsync(NotificationDto dto);
    Task<IEnumerable<NotificationDto>> GetMyAsync(string userId);
    Task<bool> MarkAsReadAsync(Guid id, string userId);
}

