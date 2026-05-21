using LearningPlatform.Application.DTOs.Units;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace LearningPlatform.API.Controllers;
//[AllowAnonymous]
[ApiController]
[Route("api/[controller]")]
public class UnitsController : ControllerBase
{
    private readonly IUnitService _units;
    public UnitsController(IUnitService units)
    {
        _units = units;
    }

    [HttpGet]
    [Authorize(Roles = "Admin,Student")]
    public async Task<IActionResult> GetUnits()
    {
        if (User.IsInRole("Student"))
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (string.IsNullOrEmpty(userId)) return Unauthorized();
            var studentUnits = await _units.GetUnitsForStudentAsync(userId);
            return Ok(studentUnits);
        }
        var list = await _units.GetUnitsAsync();
        return Ok(list);
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> CreateUnit([FromBody] CreateUnitDto dto)
    {
        try
        {
            var created = await _units.CreateUnitAsync(dto);
            return Ok(created);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id:guid}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> UpdateUnit([FromRoute] Guid id, [FromBody] CreateUnitDto dto)
    {
        try
        {
            var updated = await _units.UpdateUnitAsync(id, dto);
            return Ok(updated);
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
    public async Task<IActionResult> DeleteUnit([FromRoute] Guid id)
    {
        var ok = await _units.DeleteUnitAsync(id);
        if (!ok) return NotFound();
        return NoContent();
    }
}
