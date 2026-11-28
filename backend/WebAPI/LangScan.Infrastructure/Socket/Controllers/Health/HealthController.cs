using LangScan.Infrastructure.Socket.Other;
using Microsoft.AspNetCore.Mvc;
using Swashbuckle.AspNetCore.Annotations;
using System.Net;

namespace LangScan.Infrastructure.Socket.Controllers.Health;

[ApiController]
[Route("api/health")]
public class HealthController : ControllerBase
{
    [HttpGet]
    [SwaggerOperation(Summary = "Just a simple health check")]
    [Returns(HttpStatusCode.NoContent)]
    public IActionResult Get() => NoContent();
}
