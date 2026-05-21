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
public class QuizAttemptsController : ControllerBase
{
    private readonly IQuizService _service;
    public QuizAttemptsController(IQuizService service) { _service = service; }

    [HttpPost("start/{quizId}")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> Start(Guid quizId)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        try
        {
            return Ok(await _service.StartAttemptAsync(quizId, userId));
        }
        catch (InvalidOperationException ex) when (ex.Message == "Max attempts reached")
        {
            return StatusCode(403, new { code = "MAX_ATTEMPTS_REACHED", message = ex.Message });
        }
        catch (InvalidOperationException ex) when (ex.Message == "Quiz not available")
        {
            return NotFound(new { message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPost("{attemptId}/submit")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> Submit(Guid attemptId, [FromBody] SubmitQuizRequest request)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        request.AttemptId = attemptId;
        try
        {
            var score = await _service.SubmitAttemptAsync(request, userId);
            return Ok(new { score });
        }
        catch (InvalidOperationException ex) when (ex.Message == "Already submitted")
        {
            return Conflict(new { message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpGet("my-attempts")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> MyAttempts()
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        return Ok(await _service.GetMyAttemptsAsync(userId));
    }
}
