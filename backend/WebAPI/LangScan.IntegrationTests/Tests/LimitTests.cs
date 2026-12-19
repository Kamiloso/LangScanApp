using LangScan.Domain.Exceptions.Reasons;
using LangScan.IntegrationTests.Infrastructure;
using LangScan.Infrastructure.Socket.Controllers.Phrases.Dto;
using System.Linq;
using System.Net;
using System.Net.Http.Json;
using System.Threading.Tasks;
using Xunit;

namespace LangScan.IntegrationTests.Tests;

/// <summary>Safety limits (<see cref="LangScanFactory.SafetyCountLimit"/>), including under concurrency.</summary>
public class LimitTests(LangScanFactory factory) : ApiTest(factory)
{
    private const string HierarchiesUrl = "api/phrase-hierarchies";
    private const string PhrasesUrl = "api/phrase-hierarchies/phrases";

    [Fact]
    public async Task User_can_create_exactly_limit_groups()
    {
        var client = Factory.CreateUserClient();
        var account = await GetAccount(client);

        for (int i = 0; i < Limit; i++)
            await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(HierarchiesUrl, NewHierarchy(account.Id, 0)));

        await AssertProblem<TooManyResources>(await client.PostAsJsonAsync(HierarchiesUrl, NewHierarchy(account.Id, 0)));
        Assert.Equal(Limit, (await GetAllHierarchies(client)).Count);
    }

    [Fact]
    public async Task Group_limit_is_per_user()
    {
        var full = Factory.CreateUserClient();
        for (int i = 0; i < Limit; i++)
            await CreateHierarchy(full, 0);

        await CreateHierarchy(Factory.CreateUserClient(), 0);
    }

    [Fact]
    public async Task Deleting_a_group_frees_a_slot()
    {
        var client = Factory.CreateUserClient();
        var account = await GetAccount(client);
        PhraseHierarchyDto? last = null;
        for (int i = 0; i < Limit; i++)
            last = await CreateHierarchy(client, 0);

        await AssertStatus(await client.DeleteAsync($"{HierarchiesUrl}/{last!.PhraseGroup.Id}"), HttpStatusCode.NoContent);

        await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(HierarchiesUrl, NewHierarchy(account.Id, 0)));
    }

    [Fact]
    public async Task Hierarchy_can_be_created_with_exactly_limit_phrases()
    {
        var created = await CreateHierarchy(Factory.CreateUserClient(), phraseCount: Limit);
        Assert.Equal(Limit, created.Phrases.Count());
    }

    [Fact]
    public async Task Hierarchy_with_more_than_limit_phrases_returns_409_and_saves_nothing()
    {
        var client = Factory.CreateUserClient();
        var account = await GetAccount(client);

        await AssertProblem<TooManyResources>(await client.PostAsJsonAsync(HierarchiesUrl, NewHierarchy(account.Id, Limit + 1)));
        Assert.Empty(await GetAllHierarchies(client));
    }

    [Fact]
    public async Task Phrases_can_be_added_up_to_the_limit()
    {
        var client = Factory.CreateUserClient();
        var group = await CreateHierarchy(client, phraseCount: Limit - 1);

        await AssertOk<PhraseDto>(await client.PostAsJsonAsync(PhrasesUrl, NewPhrase(idPhraseGroup: group.PhraseGroup.Id)));
        await AssertProblem<TooManyResources>(await client.PostAsJsonAsync(PhrasesUrl, NewPhrase(idPhraseGroup: group.PhraseGroup.Id)));

        Assert.Equal(Limit, (await TryGetHierarchy(client, group.PhraseGroup.Id))!.Phrases.Count());
    }

    [Fact]
    public async Task Deleting_a_phrase_frees_a_slot()
    {
        var client = Factory.CreateUserClient();
        var group = await CreateHierarchy(client, phraseCount: Limit);

        await client.DeleteAsync($"{PhrasesUrl}/{group.Phrases.First().Id}");

        await AssertOk<PhraseDto>(await client.PostAsJsonAsync(PhrasesUrl, NewPhrase(idPhraseGroup: group.PhraseGroup.Id)));
    }

    // The limit is a soft safety net: concurrent requests may overshoot it, but must not fail
    // unexpectedly, and once the dust settles further requests are refused.

    [Fact]
    public async Task Concurrent_group_creation_is_handled_gracefully()
    {
        var client = Factory.CreateUserClient();
        var account = await GetAccount(client);

        var responses = await Task.WhenAll(Enumerable.Range(0, Limit * 4)
            .Select(_ => client.PostAsJsonAsync(HierarchiesUrl, NewHierarchy(account.Id, 0))));

        Assert.All(responses, r => Assert.Contains(r.StatusCode, new[] { HttpStatusCode.OK, HttpStatusCode.Conflict }));
        Assert.Equal(responses.Count(r => r.StatusCode == HttpStatusCode.OK), (await GetAllHierarchies(client)).Count);
        Assert.True((await GetAllHierarchies(client)).Count >= Limit);

        await AssertProblem<TooManyResources>(await client.PostAsJsonAsync(HierarchiesUrl, NewHierarchy(account.Id, 0)));
    }

    [Fact]
    public async Task Concurrent_phrase_creation_is_handled_gracefully()
    {
        var client = Factory.CreateUserClient();
        var group = await CreateHierarchy(client, phraseCount: 0);

        var responses = await Task.WhenAll(Enumerable.Range(0, Limit * 4)
            .Select(i => client.PostAsJsonAsync(PhrasesUrl, NewPhrase($"w{i}", idPhraseGroup: group.PhraseGroup.Id))));

        int saved = (await TryGetHierarchy(client, group.PhraseGroup.Id))!.Phrases.Count();

        Assert.All(responses, r => Assert.Contains(r.StatusCode, new[] { HttpStatusCode.OK, HttpStatusCode.Conflict }));
        Assert.Equal(responses.Count(r => r.StatusCode == HttpStatusCode.OK), saved);
        Assert.True(saved >= Limit);

        await AssertProblem<TooManyResources>(await client.PostAsJsonAsync(PhrasesUrl, NewPhrase(idPhraseGroup: group.PhraseGroup.Id)));
    }
}
