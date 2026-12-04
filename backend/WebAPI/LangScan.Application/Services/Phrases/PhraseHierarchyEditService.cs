using AutoInterfaceAttributes;
using LangScan.Application.Extensions;
using LangScan.Application.Extensions.Relations;
using LangScan.Application.Interfaces;
using LangScan.Application.SubServices;
using LangScan.Domain.Model.Entities;
using System.Threading.Tasks;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.Domain.Model.Requests;
using System.Linq;
using Microsoft.EntityFrameworkCore;
using LangScan.Domain.Config;

namespace LangScan.Application.Services.Phrases;

[AutoInterface]
internal class PhraseHierarchyEditService(
    IReqAuth reqAuth,
    IAppDbContext db,
    AppConfig cfg) : IPhraseHierarchyEditService
{
    public async Task<PhraseGroup> PatchPhraseGroup(long id, PhraseGroupPatch body)
    {
        var user = await reqAuth.Login();

        var phraseGroup = await db.PhraseGroups
            .WhereReferences(user)
            .FindByIdOrDefaultAsync(id) ?? throw new PhraseHierarchyNotFound();

        phraseGroup.ApplyPatch(body);
        await db.SaveChangesAsync();

        return phraseGroup;
    }

    public async Task<Phrase> PatchPhrase(long id, PhrasePatch body)
    {
        var user = await reqAuth.Login();

        var phrase = await GetOwnershipAuthorizedPhrase(user, id);

        phrase.ApplyPatch(body);
        await db.SaveChangesAsync();

        return phrase;
    }

    public async Task<Phrase> PostPhrase(Phrase phrase)
    {
        var user = await reqAuth.Login();

        phrase.SanitizeForCreation();
        
        await AuthorizePresentOrFutureOwnership(user, phrase);

        int estimatedCount = await db.Phrases
            .Where(p => p.IdPhraseGroup == phrase.IdPhraseGroup)
            .CountAsync();

        if (estimatedCount >= cfg.SafetyCountLimit)
            throw new TooManyResources();

        db.Phrases.Add(phrase);
        await db.SaveChangesAsync();

        return phrase;
    }

    public async Task DeletePhrase(long id)
    {
        var user = await reqAuth.Login();

        try
        {
            var phrase = await GetOwnershipAuthorizedPhrase(user, id);

            db.Phrases.Remove(phrase);
            await db.SaveChangesAsync();
        }
        catch (PhraseHierarchyNotFound) { }
    }

    private async Task<Phrase> GetOwnershipAuthorizedPhrase(User user, long id)
    {
        var phrase = await db.Phrases
            .FindByIdOrDefaultAsync(id) ?? throw new PhraseHierarchyNotFound();

        await AuthorizePresentOrFutureOwnership(user, phrase);

        return phrase;
    }

    private async Task AuthorizePresentOrFutureOwnership(User user, Phrase phrase)
    {
        _ = await db.PhraseGroups
            .WhereReferences(user)
            .WhereContains(phrase)
            .ToSingleAsync() ?? throw new PhraseHierarchyNotFound();
    }
}
