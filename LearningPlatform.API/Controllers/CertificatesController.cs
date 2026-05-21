using System.Security.Claims;
using System.Threading.Tasks;
using LearningPlatform.Application.Interfaces.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class CertificatesController : ControllerBase
{
    private readonly ICertificateService _certs;
    public CertificatesController(ICertificateService certs) { _certs = certs; }

    [HttpGet("my")]
    [Authorize(Roles = "Student")]
    public async Task<IActionResult> MyCertificates()
    {
        var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrEmpty(userId)) return Unauthorized();
        var list = await _certs.GetMyCertificatesAsync(userId);
        return Ok(list);
    }
}

