using System;
using System.Security.Claims;
using System.Threading.Tasks;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ProgressController : ControllerBase
{
    private readonly IAnalyticsService _analytics;
    public ProgressController(IAnalyticsService analytics) { _analytics = analytics; }

    [HttpGet("my")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> MyProgress()
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        var data = await _analytics.GetMyProgressAsync(userId);
        return Ok(data);
    }

    [HttpGet("my-activities")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> MyActivities([FromQuery] DateTime? since)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        var data = await _analytics.GetMyActivitiesAsync(userId, since);
        return Ok(data);
    }
}

