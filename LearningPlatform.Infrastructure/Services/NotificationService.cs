using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Analytics;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Domain.Entities;
using LearningPlatform.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.Infrastructure.Services;

public class NotificationService : INotificationService
{
    private readonly ApplicationDbContext _db;
    public NotificationService(ApplicationDbContext db) { _db = db; }

    public async Task<NotificationDto> CreateAsync(NotificationDto dto)
    {
        var n = new Notification
        {
            Id = Guid.NewGuid(),
            RecipientId = dto.RecipientId,
            Title = dto.Title,
            Message = dto.Message,
            Type = dto.Type,
            IsRead = false,
            CreatedAt = DateTime.UtcNow
        };
        _db.Notifications.Add(n);
        await _db.SaveChangesAsync();
        return new NotificationDto
        {
            Id = n.Id,
            RecipientId = n.RecipientId,
            Title = n.Title,
            Message = n.Message,
            Type = n.Type,
            IsRead = n.IsRead,
            CreatedAt = n.CreatedAt
        };
    }

    public async Task<IEnumerable<NotificationDto>> GetMyAsync(string userId)
    {
        return await _db.Notifications
            .Where(n => n.RecipientId == userId)
            .OrderByDescending(n => n.CreatedAt)
            .Select(n => new NotificationDto
            {
                Id = n.Id,
                RecipientId = n.RecipientId,
                Title = n.Title,
                Message = n.Message,
                Type = n.Type,
                IsRead = n.IsRead,
                CreatedAt = n.CreatedAt
            })
            .ToListAsync();
    }

    public async Task<bool> MarkAsReadAsync(Guid id, string userId)
    {
        var n = await _db.Notifications.FirstOrDefaultAsync(x => x.Id == id && x.RecipientId == userId);
        if (n == null) return false;
        if (!n.IsRead) n.IsRead = true;
        await _db.SaveChangesAsync();
        return true;
    }
}

