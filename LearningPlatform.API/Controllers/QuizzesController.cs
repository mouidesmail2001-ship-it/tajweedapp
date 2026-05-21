using System;
using System.Security.Claims;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.Quizzes;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class QuizzesController : ControllerBase
{
    private readonly IQuizService _quizzes;
    public QuizzesController(IQuizService quizzes) { _quizzes = quizzes; }

    [HttpGet("by-lesson/{lessonId}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> GetByLesson(Guid lessonId)
    {
        try
        {
            return Ok(await _quizzes.GetQuizzesByLessonAsync(lessonId));
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Create([FromBody] CreateQuizDto dto)
    {
        try
        {
            var result = await _quizzes.CreateQuizAsync(dto);
            return Ok(result);
        }
        catch (KeyNotFoundException)
        {
            return NotFound(new { message = "Lesson not found" });
        }
    }

    [HttpPut("{id:guid}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Update(Guid id, [FromBody] CreateQuizDto dto)
    {
        try
        {
            return Ok(await _quizzes.UpdateQuizAsync(id, dto));
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpDelete("{id:guid}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Delete(Guid id)
    {
        try
        {
            return Ok(await _quizzes.DeleteQuizAsync(id));
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpGet("available/{lessonId}")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> GetAvailable(Guid lessonId)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        try
        {
            return Ok(await _quizzes.GetAvailableQuizzesAsync(lessonId, userId));
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
}
