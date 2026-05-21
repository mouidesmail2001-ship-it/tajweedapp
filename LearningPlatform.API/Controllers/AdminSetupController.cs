using System;
using System.Threading.Tasks;
using LearningPlatform.Domain.Entities;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Hosting;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AdminSetupController : ControllerBase
{
    private readonly UserManager<User> _userManager;
    private readonly IHostEnvironment _env;
    public AdminSetupController(UserManager<User> userManager, IHostEnvironment env)
    {
        _userManager = userManager;
        _env = env;
    }

    // One-time helper to promote a Gmail user to Admin in Development only
    // GET /api/admin-setup/promote?email=your.admin@gmail.com&secret=YOUR_SECRET
    [HttpGet("promote")]
    [AllowAnonymous]
    public async Task<IActionResult> Promote([FromQuery] string email, [FromQuery] string secret)
    {
        if (!_env.IsDevelopment())
            return Forbid();

        var expected = Environment.GetEnvironmentVariable("ADMIN_SETUP_SECRET");
        if (string.IsNullOrWhiteSpace(expected) || !string.Equals(secret, expected))
            return Unauthorized(new { message = "invalid secret" });

        if (string.IsNullOrWhiteSpace(email) || !email.EndsWith("@gmail.com", StringComparison.OrdinalIgnoreCase))
            return BadRequest(new { message = "email must be a gmail address" });

        var user = await _userManager.FindByEmailAsync(email);
        if (user == null)
            return NotFound(new { message = "user not found; register first" });

        if (!await _userManager.IsInRoleAsync(user, "Admin"))
        {
            var res = await _userManager.AddToRoleAsync(user, "Admin");
            if (!res.Succeeded)
                return BadRequest(new { message = "failed to assign role" });
        }

        return Ok(new { promoted = true, email });
    }
}
