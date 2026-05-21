using System;
using System.Linq;
using System.Threading.Tasks;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OralSegmentsController : ControllerBase
{
    private readonly IOralTestService _oralService;
    public OralSegmentsController(IOralTestService oralService)
    {
        _oralService = oralService;
    }

    [HttpPost("upload/{oralTestId}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> UploadTemplate(Guid oralTestId,
        [FromQuery] int index,
        [FromQuery] bool isCorrect,
        [FromQuery] string note,
        [FromForm] IFormFile file)
    {
        if (file == null || file.Length == 0) return BadRequest(new { message = "Invalid file" });
        try
        {
            var result = await _oralService.UploadSegmentTemplateAsync(oralTestId, index, isCorrect, note ?? string.Empty, file);
            return Ok(result);
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpGet("list/{oralTestId}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> List(Guid oralTestId)
    {
        try
        {
            var list = await _oralService.GetSegmentTemplatesAsync(oralTestId);
            return Ok(list);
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
            var ok = await _oralService.DeleteSegmentTemplateAsync(id);
            if (!ok) return NotFound();
            return Ok(new { message = "Deleted" });
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
}
