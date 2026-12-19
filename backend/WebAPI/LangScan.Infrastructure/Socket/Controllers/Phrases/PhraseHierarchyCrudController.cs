using LangScan.Application.Services.Phrases;
using LangScan.Domain.Model.Composite;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.Infrastructure.Socket.Other;
using LangScan.Infrastructure.Socket.Controllers.Phrases.Dto;
using LangScan.Infrastructure.Socket.Extensions;
using LangScan.Infrastructure.Technology;
using Microsoft.AspNetCore.Mvc;
using Swashbuckle.AspNetCore.Annotations;
using System.Collections.Generic;
using System.Net;
using System.Threading.Tasks;

namespace LangScan.Infrastructure.Socket.Controllers.Phrases;

[ApiController]
[Throws<AuthorizationRequired>]
[Route("api/phrase-hierarchies")]
public class PhraseHierarchyCrudController(
    IRequestRetrySystem retry,
    IPhraseHierarchyCrudService service,
    PhraseMapper mapper) : CrudControllerExtension<PhraseHierarchy, PhraseHierarchyDto>(service, mapper, retry)
{
    [HttpGet("{id}")]
    [SwaggerOperation(Summary = "Get specific phrase hierarchy")]
    [Returns<PhraseHierarchyDto>(HttpStatusCode.OK)]
    [Throws<PhraseHierarchyNotFound>]
    public Task<ActionResult<PhraseHierarchyDto>> GetPhraseHierarchy(
        [FromRoute] long id)
        => Get(id);

    [HttpGet]
    [SwaggerOperation(Summary = "Get all phrase hierarchies")]
    [Returns<IEnumerable<PhraseHierarchyDto>>(HttpStatusCode.OK)]
    public Task<ActionResult<IEnumerable<PhraseHierarchyDto>>> GetAllPhraseHierarchies()
        => GetAll();

    [HttpPost]
    [SwaggerOperation(Summary = "Create new phrase hierarchy")]
    [Returns<PhraseHierarchyDto>(HttpStatusCode.OK)]
    [Throws<InvalidUserReference>]
    [Throws<LanguageNotFound>]
    [Throws<TooManyResources>]
    public Task<ActionResult<PhraseHierarchyDto>> PostPhraseHierarchy(
        [FromBody] PhraseHierarchyDto bodyDto)
        => Post(bodyDto);

    [HttpDelete("{id}")]
    [SwaggerOperation(Summary = "Delete specific phrase hierarchy")]
    [Returns(HttpStatusCode.NoContent)]
    public Task<ActionResult> DeletePhraseHierarchy(
        [FromRoute] long id)
        => Delete(id);
}
