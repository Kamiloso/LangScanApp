using LangScan.Application.Services.Phrases;
using LangScan.Domain.Model.Composite;
using LangScan.Domain.Model.Entities;
using LangScan.Domain.Model.Requests;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.Infrastructure.Socket.Other;
using LangScan.Infrastructure.Socket.Controllers.Phrases.Dto;
using LangScan.Infrastructure.Socket.Extensions;
using LangScan.Infrastructure.Technology;
using Microsoft.AspNetCore.Mvc;
using Swashbuckle.AspNetCore.Annotations;
using System.Net;
using System.Threading.Tasks;

namespace LangScan.Infrastructure.Socket.Controllers.Phrases;

[ApiController]
[Throws<AuthorizationRequired>]
[Route("api/phrase-hierarchies")]
public class PhraseHierarchyController(
    IRequestRetrySystem retry,
    IPhraseHierarchyEditService editService,
    IPhraseHierarchyGenerateUseCase phraseHierarchyGenerate,
    PhraseMapper mapper) : ControllerExtension(retry)
{
    [HttpPatch("phrase-groups/{id}")]
    [SwaggerOperation(Summary = "Update phrase group details")]
    [Returns<PhraseGroupDto>(HttpStatusCode.OK)]
    [Throws<PhraseHierarchyNotFound>]
    public async Task<ActionResult<PhraseGroupDto>> PatchPhraseGroup(
        [FromRoute] long id,
        [FromBody] PhraseGroupPatchDto bodyDto) => await Run(
        executor: async () =>
        {
            PhraseGroupPatch body = mapper.ToDomain(bodyDto);
            PhraseGroup result = await editService.PatchPhraseGroup(id, body);
            return mapper.ToDto(result);
        }
    );

    [HttpPatch("phrases/{id}")]
    [SwaggerOperation(Summary = "Update phrase details")]
    [Returns<PhraseDto>(HttpStatusCode.OK)]
    [Throws<PhraseHierarchyNotFound>]
    public async Task<ActionResult<PhraseDto>> PatchPhrase(
        [FromRoute] long id,
        [FromBody] PhrasePatchDto bodyDto) => await Run(
        executor: async () =>
        {
            PhrasePatch body = mapper.ToDomain(bodyDto);
            Phrase result = await editService.PatchPhrase(id, body);
            return mapper.ToDto(result);
        }
    );

    [HttpPost("phrases")]
    [SwaggerOperation(Summary = "Create new phrase")]
    [Returns<PhraseDto>(HttpStatusCode.OK)]
    [Throws<PhraseHierarchyNotFound>]
    [Throws<TooManyResources>]
    public async Task<ActionResult<PhraseDto>> PostPhrase(
        [FromBody] PhraseDto bodyDto) => await Run(
        executor: async () =>
        {
            Phrase body = mapper.ToDomain(bodyDto);
            Phrase result = await editService.PostPhrase(body);
            return mapper.ToDto(result);
        }
    );

    [HttpDelete("phrases/{id}")]
    [SwaggerOperation(Summary = "Delete phrase")]
    [Returns(HttpStatusCode.NoContent)]
    public async Task<ActionResult> DeletePhrase(
        [FromRoute] long id) => await Run(
        executor: async () =>
        {
            await editService.DeletePhrase(id);
        },
        success: NoContent
    );

    [HttpPost("generate")]
    [SwaggerOperation(Summary = "Generate new phrase hierarchy")]
    [Returns<PhraseHierarchyDto>(HttpStatusCode.OK)]
    [Throws<LanguageNotFound>]
    [Throws<TooManyResources>]
    [Throws<AiUnavailable>]
    public async Task<ActionResult<PhraseHierarchyDto>> GeneratePhraseHierarchy(
        [FromBody] PhraseHierarchyGenerateDto bodyDto) => await Run(
        executor: async () =>
        {
            PhraseHierarchyGenerate body = mapper.ToDomain(bodyDto);
            PhraseHierarchy result = await phraseHierarchyGenerate.Execute(body);
            return mapper.ToDto(result);
        }
    );
}
