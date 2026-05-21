using System;
using System.Collections.Generic;
using System.Security.Claims;
using System.Threading.Tasks;
using LearningPlatform.Application.DTOs.OralTests;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OralTestsController : ControllerBase
{
    private readonly IOralTestService _oralTestService;

    public OralTestsController(IOralTestService oralTestService)
    {
        _oralTestService = oralTestService;
    }
 
     [HttpPost("upload-reference")]
     [Authorize(Roles = "Admin")]
     public async Task<IActionResult> UploadReference([FromForm] IFormFile file)
     {
         try
         {
             var url = await _oralTestService.UploadReferenceAudioAsync(file);
             return Ok(new { url });
         }
         catch (ArgumentException ex)
         {
             return BadRequest(new { message = ex.Message });
         }
     }

    [HttpGet("by-lesson/{lessonId}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> GetByLesson(Guid lessonId)
    {
        try
        {
            var oralTests = await _oralTestService.GetOralTestsByLessonAsync(lessonId);
            return Ok(oralTests);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpGet("by-unit/{unitId}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> GetByUnit(Guid unitId)
    {
        try
        {
            var oralTests = await _oralTestService.GetOralTestsByUnitAsync(unitId);
            return Ok(oralTests);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpGet("available")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> GetAvailable([FromQuery] Guid? lessonId, [FromQuery] Guid? unitId)
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId))
            return Unauthorized();

        try
        {
            var oralTests = await _oralTestService.GetAvailableOralTestsAsync(lessonId, unitId, userId);
            return Ok(oralTests);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Create([FromBody] CreateOralTestDto dto)
    {
        try
        {
            var result = await _oralTestService.CreateOralTestAsync(dto);
            return Ok(result);
        }
        catch (KeyNotFoundException ex)
        {
            return NotFound(new { message = ex.Message });
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id:guid}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Update(Guid id, [FromBody] CreateOralTestDto dto)
    {
        try
        {
            var result = await _oralTestService.UpdateOralTestAsync(id, dto);
            return Ok(result);
        }
        catch (KeyNotFoundException)
        {
            return NotFound();
        }
        catch (Exception ex)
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
            var result = await _oralTestService.DeleteOralTestAsync(id);
            if (!result)
                return NotFound();

            return Ok(new { message = "Oral test deleted successfully" });
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
}
