using System.Security.Claims;
using LearningPlatform.Application.DTOs.Lessons;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace LearningPlatform.API.Controllers;

[Route("api/[controller]")]
[ApiController]
public class LessonsController : ControllerBase
{
    private readonly ILessonService _lessonService;

    public LessonsController(ILessonService lessonService)
    {
        _lessonService = lessonService;
    }

    // Admin Endpoints
    [HttpGet("by-unit/{unitId}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> GetLessonsByUnit(Guid unitId)
    {
        var lessons = await _lessonService.GetLessonsByUnitAsync(unitId);
        return Ok(lessons);
    }

    [HttpGet("{id}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> GetLessonById(Guid id)
    {
        try
        {
            var lesson = await _lessonService.GetLessonByIdAsync(id);
            return Ok(lesson);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> CreateLesson([FromBody] CreateLessonDto dto)
    {
        var result = await _lessonService.CreateLessonAsync(dto);
        return CreatedAtAction(nameof(GetLessonById), new { id = result.Id }, result);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> UpdateLesson(Guid id, [FromBody] CreateLessonDto dto)
    {
        try
        {
            var result = await _lessonService.UpdateLessonAsync(id, dto);
            return Ok(result);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> DeleteLesson(Guid id)
    {
        var result = await _lessonService.DeleteLessonAsync(id);
        if (!result) return NotFound();
        return NoContent();
    }

    [HttpPatch("{id}/publish")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> TogglePublishStatus(Guid id)
    {
        var result = await _lessonService.TogglePublishStatusAsync(id);
        if (!result) return NotFound();
        return Ok();
    }

    // Student Endpoints
    [HttpGet("published/{unitId}")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> GetPublishedLessonsByUnit(Guid unitId)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        var lessons = await _lessonService.GetAccessibleLessonsByUnitAsync(unitId, userId);
        return Ok(lessons);
    }

    [HttpGet("{id}/student")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> GetStudentLessonById(Guid id)
    {
        try
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (string.IsNullOrEmpty(userId)) return Unauthorized();

            var lesson = await _lessonService.GetStudentLessonByIdAsync(id, userId);
            return Ok(lesson);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex) when (ex.Message == "Prerequisites not met")
        {
            return StatusCode(403, new { code = "PREREQUISITES_NOT_MET", message = ex.Message });
        }
    }

    [HttpPost("{id}/complete")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> MarkLessonAsCompleted(Guid id)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();

        var result = await _lessonService.MarkLessonAsCompletedAsync(id, userId);
        if (!result) return NotFound();
        return Ok(new { message = "Lesson marked as completed" });
    }
}
