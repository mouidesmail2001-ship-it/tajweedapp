using System;
using System.Security.Claims;
using System.Threading.Tasks;
using System.Collections.Generic;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OralAttemptsController : ControllerBase
{
    private readonly IOralTestService _oralTestService;

    public OralAttemptsController(IOralTestService oralTestService)
    {
        _oralTestService = oralTestService;
    }

    [HttpPost("upload/{oralTestId}")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> UploadAttempt(Guid oralTestId, [FromForm] IFormFile file, [FromForm] string? transcript, [FromForm] string? segments)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId))
            return Unauthorized();

        try
        {
            var result = await _oralTestService.SubmitOralAttemptAsync(oralTestId, userId, file, transcript, segments);
            return Ok(result);
        }
        catch (KeyNotFoundException)
        {
            return NotFound(new { message = "Oral test not found" });
        }
        catch (DbUpdateException ex)
        {
            return BadRequest(new { message = ex.InnerException?.Message ?? ex.Message });
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
}
