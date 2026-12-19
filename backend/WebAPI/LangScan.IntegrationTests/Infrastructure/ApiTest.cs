using LangScan.Domain.Exceptions;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.Infrastructure.Socket.Controllers.Accounts.Dto;
using LangScan.Infrastructure.Socket.Controllers.Phrases.Dto;
using LangScan.Infrastructure.Socket.Other;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Http.Json;
using System.Text;
using System.Threading.Tasks;
using Xunit;

namespace LangScan.IntegrationTests.Infrastructure;

public abstract class ApiTest(LangScanFactory factory)
{
    protected const int Limit = LangScanFactory.SafetyCountLimit;

    protected const long Polish = 1;
    protected const long English = 2;
    protected const long Spanish = 3;
    protected const long MissingLanguage = 999_999;
    protected const long MissingId = long.MaxValue;

    protected LangScanFactory Factory { get; } = factory;

    // Requests

    protected static Task<HttpResponseMessage> SendJson(HttpClient client, HttpMethod method, string url, string json)
        => client.SendAsync(new HttpRequestMessage(method, url)
        {
            Content = new StringContent(json, Encoding.UTF8, "application/json")
        });

    protected static Task<HttpResponseMessage> Patch<T>(HttpClient client, string url, T body)
        => client.PatchAsJsonAsync(url, body);

    // Assertions

    protected static async Task<T> AssertOk<T>(HttpResponseMessage response)
    {
        await AssertStatus(response, HttpStatusCode.OK);
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }

    protected static async Task AssertStatus(HttpResponseMessage response, HttpStatusCode expected)
    {
        if (response.StatusCode != expected)
        {
            string body = await response.Content.ReadAsStringAsync();
            Assert.Fail($"Expected {(int)expected} {expected}, got {(int)response.StatusCode} {response.StatusCode}: {body}");
        }
    }

    /// <summary>Asserts the response is exactly the documented error of <typeparamref name="T"/>.</summary>
    protected static async Task<ProblemDto> AssertProblem<T>(HttpResponseMessage response)
        where T : AbortException, new()
    {
        var expected = new T();
        await AssertStatus(response, (HttpStatusCode)expected.Status);

        var problem = await response.Content.ReadFromJsonAsync<ProblemDto>();

        Assert.NotNull(problem);
        Assert.Equal(expected.Status, problem.Status);
        Assert.Equal(expected.Title, problem.Title);
        Assert.Equal("about:blank", problem.Type);

        // Validation details list the offending fields, so they differ from the default text
        if (typeof(T) == typeof(InvalidRequest))
            Assert.False(string.IsNullOrWhiteSpace(problem.Detail));
        else
            Assert.Equal(expected.Detail, problem.Detail);

        return problem;
    }

    // Builders

    protected static PhraseDto NewPhrase(string word = "gato", long id = 0, long idPhraseGroup = 0) => new(
        Id: id,
        IdPhraseGroup: idPhraseGroup,
        WordKnown: $"known:{word}",
        WordLearning: word,
        DefinitionKnown: $"definition-known:{word}",
        DefinitionLearning: $"definition-learning:{word}");

    protected static PhraseHierarchyDto NewHierarchy(
        long idUser,
        int phraseCount = 2,
        long known = Polish,
        long learning = Spanish,
        string? proficiency = "B1",
        string name = "Group",
        string description = "Description")
        => new()
        {
            PhraseGroup = new PhraseGroupDto(
                Id: 0,
                IdUser: idUser,
                IdLanguageKnown: known,
                IdLanguageLearning: learning,
                ProficiencyLevel: proficiency,
                Name: name,
                Description: description),
            Phrases = Enumerable.Range(1, phraseCount).Select(i => NewPhrase($"word{i}")).ToList()
        };

    protected static PhraseHierarchyGenerateDto NewGenerate(
        string textBlock,
        long known = Polish,
        long learning = Spanish,
        string? proficiency = "A2")
        => new(
            Name: "Generated",
            Description: "Generated description",
            IdLangKnown: known,
            IdLangLearning: learning,
            ProficiencyLevel: proficiency,
            TextBlock: textBlock);

    protected static string UniqueMarker() => $"m{Guid.NewGuid():N}";

    // Shortcuts

    protected static async Task<AccountDto> GetAccount(HttpClient client)
        => await AssertOk<AccountDto>(await client.GetAsync("api/account"));

    protected static async Task<PhraseHierarchyDto> CreateHierarchy(HttpClient client, int phraseCount = 2)
    {
        var account = await GetAccount(client);
        var response = await client.PostAsJsonAsync("api/phrase-hierarchies", NewHierarchy(account.Id, phraseCount));
        return await AssertOk<PhraseHierarchyDto>(response);
    }

    protected static async Task<PhraseHierarchyDto?> TryGetHierarchy(HttpClient client, long id)
    {
        var response = await client.GetAsync($"api/phrase-hierarchies/{id}");

        if (response.StatusCode == HttpStatusCode.NotFound)
            return null;

        return await AssertOk<PhraseHierarchyDto>(response);
    }

    protected static async Task<List<PhraseHierarchyDto>> GetAllHierarchies(HttpClient client)
        => await AssertOk<List<PhraseHierarchyDto>>(await client.GetAsync("api/phrase-hierarchies"));
}
