using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Routing;

namespace LearningPlatform.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class DebugController : ControllerBase
{
    private readonly EndpointDataSource _dataSource;
    public DebugController(EndpointDataSource dataSource)
    {
        _dataSource = dataSource;
    }

    [HttpGet("routes")]
    public IActionResult Routes()
    {
        var routes = _dataSource.Endpoints
            .OfType<RouteEndpoint>()
            .Select(e => new {
                pattern = e.RoutePattern.RawText,
                display = e.DisplayName
            })
            .ToList();
        return Ok(routes);
    }
}
