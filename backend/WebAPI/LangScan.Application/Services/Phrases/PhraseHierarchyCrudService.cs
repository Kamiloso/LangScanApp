using AutoInterfaceAttributes;
using LangScan.Application.Extensions;
using LangScan.Application.Extensions.Entities;
using LangScan.Application.Extensions.Relations;
using LangScan.Application.Interfaces;
using LangScan.Application.SubServices;
using LangScan.Domain.Config;
using LangScan.Domain.Crud;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.Domain.Model.Composite;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Threading.Tasks;

namespace LangScan.Application.Services.Phrases;

partial interface IPhraseHierarchyCrudService : ICrudService<PhraseHierarchy>;

[AutoInterface]
internal class PhraseHierarchyCrudService(
    IReqAuth reqAuth,
    IAppDbContext db,
    AppConfig cfg) : IPhraseHierarchyCrudService
{
    public async Task<PhraseHierarchy> Get(long id)
    {
        var user = await reqAuth.Login();

        return await db.PhraseGroups
            .WhereId(id)
            .WhereReferences(user)
            .AssembleHierarchies(db.Phrases)
            .ToSingleAsync() ?? throw new PhraseHierarchyNotFound();
    }

    public async Task<IEnumerable<PhraseHierarchy>> GetAll()
    {
        var user = await reqAuth.Login();

        return await db.PhraseGroups
            .WhereReferences(user)
            .AssembleHierarchies(db.Phrases)
            .ToListAsync();
    }

    public async Task<PhraseHierarchy> Post(PhraseHierarchy body)
    {
        var user = await reqAuth.Login();

        body.SanitizeForCreation();

        if (!body.ReferencesUser(user))
            throw new InvalidUserReference(); // user deletion is forbidden

        if (!await body.PhraseGroup.ReferencedLanguagesExistAsync(db.Languages))
            throw new LanguageNotFound(); // language deletion is forbidden

        int estimatedCount = await db.PhraseGroups
            .WhereReferences(user)
            .CountAsync();

        if (estimatedCount >= cfg.SafetyCountLimit || body.Phrases.Count() > cfg.SafetyCountLimit)
            throw new TooManyResources();

        return await db.UseTransaction(IsolationLevel.ReadCommitted, async () =>
        {
            db.PhraseGroups.Add(body.PhraseGroup);

            await db.SaveChangesAsync();

            body.UpdateChildrenReferences();
            db.Phrases.AddRange(body.Phrases);

            await db.SaveChangesAsync();

            return body;
        });
    }

    public async Task Delete(long id)
    {
        var user = await reqAuth.Login();

        await db.PhraseGroups
            .WhereId(id)
            .WhereReferences(user)
            .ExecuteDeleteAsync();
    }
}
