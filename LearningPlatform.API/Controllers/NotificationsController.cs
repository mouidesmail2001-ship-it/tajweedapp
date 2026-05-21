using System;
using System.Security.Claims;
using System.Threading.Tasks;
using System.Linq;
using LearningPlatform.Application.DTOs.Analytics;
using LearningPlatform.Application.Interfaces.Services;
using LearningPlatform.Domain.Entities;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Identity;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class NotificationsController : ControllerBase
{
    private readonly INotificationService _notifications;
    private readonly UserManager<User> _userManager;
    public NotificationsController(INotificationService notifications, UserManager<User> userManager)
    {
        _notifications = notifications;
        _userManager = userManager;
    }

    [HttpGet("my")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> MyNotifications()
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        var list = await _notifications.GetMyAsync(userId);
        return Ok(list);
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Create([FromBody] NotificationDto dto)
    {
        if (string.IsNullOrEmpty(dto.RecipientId))
        {
            var students = await _userManager.GetUsersInRoleAsync("Student");
            var results = new System.Collections.Generic.List<NotificationDto>();
            foreach (var s in students)
            {
                var item = await _notifications.CreateAsync(new NotificationDto
                {
                    RecipientId = s.Id,
                    Title = dto.Title,
                    Message = dto.Message,
                    Type = dto.Type
                });
                results.Add(item);
            }
            return Ok(results);
        }
        else
        {
            var created = await _notifications.CreateAsync(dto);
            return Ok(created);
        }
    }

    [HttpPost("{id:guid}/read")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> MarkAsRead([FromRoute] Guid id)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        var ok = await _notifications.MarkAsReadAsync(id, userId);
        if (!ok) return NotFound();
        return NoContent();
    }

    [HttpGet("students")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> GetStudents()
    {
        var students = await _userManager.GetUsersInRoleAsync("Student");
        var list = students.Select(s => new { id = s.Id, name = $"{s.FirstName} {s.LastName}".Trim() }).ToList();
        return Ok(list);
    }
}
