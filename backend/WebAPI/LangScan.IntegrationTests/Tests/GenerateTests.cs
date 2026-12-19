using LangScan.Domain.Config;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.IntegrationTests.Infrastructure;
using LangScan.Infrastructure.Socket.Controllers.Phrases.Dto;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Json;
using System.Threading.Tasks;
using Xunit;

namespace LangScan.IntegrationTests.Tests;

public class GenerateTests(LangScanFactory factory) : ApiTest(factory)
{
    private const string Url = "api/phrase-hierarchies/generate";

    [Fact]
    public async Task Generate_creates_and_persists_hierarchy_from_ai_response()
    {
        var client = Factory.CreateUserClient();
        var account = await GetAccount(client);
        string marker = UniqueMarker();
        var request = NewGenerate($"{marker} gato perro gato");

        var created = await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, request));

        Assert.True(created.PhraseGroup.Id > 0);
        Assert.Equal(
            new PhraseGroupDto(created.PhraseGroup.Id, account.Id, request.IdLangKnown, request.IdLangLearning, request.ProficiencyLevel, request.Name, request.Description),
            created.PhraseGroup);
        Assert.Equal([marker, "gato", "perro"], created.Phrases.Select(p => p.WordLearning));
        Assert.All(created.Phrases, p => Assert.Equal(FakeAiBrain.Translate(p.WordLearning).WordKnown, p.WordKnown));
        Assert.All(created.Phrases, p => Assert.Equal(created.PhraseGroup.Id, p.IdPhraseGroup));

        var fetched = (await TryGetHierarchy(client, created.PhraseGroup.Id))!;
        Assert.Equal(created.PhraseGroup, fetched.PhraseGroup);
        Assert.Equal(created.Phrases.OrderBy(p => p.Id), fetched.Phrases.OrderBy(p => p.Id));
    }

    [Theory]
    [InlineData("B2")]
    [InlineData(null)]
    public async Task Generate_passes_languages_proficiency_and_text_to_ai_once(string? proficiency)
    {
        string marker = UniqueMarker();
        var request = NewGenerate($"{marker} hola", known: English, learning: Spanish, proficiency: proficiency);

        await AssertOk<PhraseHierarchyDto>(await Factory.CreateUserClient().PostAsJsonAsync(Url, request));

        var aiRequest = Assert.Single(FakeAiBrain.RequestsContaining(marker));
        Assert.Equal(("english", "spanish", proficiency, request.TextBlock),
            (aiRequest.LangKnownEnglishName, aiRequest.LangLearningEnglishName, aiRequest.ProficiencyLevel, aiRequest.TextBlock));
    }

    [Fact]
    public async Task Generate_with_empty_ai_response_creates_empty_hierarchy()
    {
        var client = Factory.CreateUserClient();
        var created = await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, NewGenerate("[ai:count:0]")));

        Assert.Empty(created.Phrases);
        Assert.Single(await GetAllHierarchies(client));
    }

    [Fact]
    public async Task Generate_when_ai_is_unavailable_returns_503_and_saves_nothing()
    {
        var client = Factory.CreateUserClient();

        await AssertProblem<AiUnavailable>(await client.PostAsJsonAsync(Url, NewGenerate("[ai:unavailable] text")));

        Assert.Empty(await GetAllHierarchies(client));
    }

    [Fact]
    public async Task Generate_accepts_ai_response_at_phrase_limit()
    {
        var created = await AssertOk<PhraseHierarchyDto>(
            await Factory.CreateUserClient().PostAsJsonAsync(Url, NewGenerate($"[ai:count:{Limit}]")));

        Assert.Equal(Limit, created.Phrases.Count());
    }

    [Fact]
    public async Task Generate_with_ai_response_over_phrase_limit_returns_409_and_saves_nothing()
    {
        var client = Factory.CreateUserClient();

        await AssertProblem<TooManyResources>(await client.PostAsJsonAsync(Url, NewGenerate($"[ai:count:{Limit + 1}]")));

        Assert.Empty(await GetAllHierarchies(client));
    }

    [Theory]
    [InlineData(MissingLanguage, Spanish)]
    [InlineData(Polish, MissingLanguage)]
    [InlineData(0L, 0L)]
    public async Task Generate_with_missing_language_returns_404_without_calling_ai(long known, long learning)
    {
        var client = Factory.CreateUserClient();
        string marker = UniqueMarker();

        await AssertProblem<LanguageNotFound>(await client.PostAsJsonAsync(Url, NewGenerate(marker, known, learning)));

        Assert.Empty(FakeAiBrain.RequestsContaining(marker));
        Assert.Empty(await GetAllHierarchies(client));
    }

    [Fact]
    public async Task Generate_when_user_is_at_group_limit_returns_409()
    {
        var client = Factory.CreateUserClient();
        for (int i = 0; i < Limit; i++)
            await CreateHierarchy(client, phraseCount: 0);

        await AssertProblem<TooManyResources>(await client.PostAsJsonAsync(Url, NewGenerate("hola")));

        Assert.Equal(Limit, (await GetAllHierarchies(client)).Count);
    }

    [Fact]
    public async Task Generate_preserves_text_with_backticks_and_unicode()
    {
        string marker = UniqueMarker();
        string text = $"{marker} `código` żółw 🐢";

        var created = await AssertOk<PhraseHierarchyDto>(await Factory.CreateUserClient().PostAsJsonAsync(Url, NewGenerate(text)));

        Assert.Equal(text, Assert.Single(FakeAiBrain.RequestsContaining(marker)).TextBlock);
        Assert.Contains(created.Phrases, p => p.WordLearning == "🐢");
    }

    [Fact]
    public async Task Generate_accepts_text_block_at_max_length()
    {
        // Short words: the fake AI turns each distinct word into a phrase, which must fit its column
        string text = string.Concat(Enumerable.Repeat("ab ", Const.LEN_65535 / 3));
        Assert.Equal(Const.LEN_65535, text.Length);

        await AssertOk<PhraseHierarchyDto>(await Factory.CreateUserClient().PostAsJsonAsync(Url, NewGenerate(text)));
    }

    [Theory]
    [InlineData("text")]
    [InlineData("name")]
    [InlineData("description")]
    [InlineData("proficiency")]
    [InlineData("empty proficiency")]
    public async Task Generate_rejects_invalid_fields_without_calling_ai(string field)
    {
        string marker = UniqueMarker();
        var request = NewGenerate(marker);

        request = field switch
        {
            "text" => request with { TextBlock = marker + new string('a', Const.LEN_65535) },
            "name" => request with { Name = new string('a', Const.LEN_255 + 1) },
            "description" => request with { Description = new string('a', Const.LEN_65535 + 1) },
            "proficiency" => request with { ProficiencyLevel = "Z9" },
            "empty proficiency" => request with { ProficiencyLevel = "" },
            _ => request
        };

        await AssertProblem<InvalidRequest>(await Factory.CreateUserClient().PostAsJsonAsync(Url, request));
        Assert.Empty(FakeAiBrain.RequestsContaining(marker));
    }

    [Theory]
    [InlineData("""{"name":"n","description":"d","idLangKnown":1,"idLangLearning":2,"proficiencyLevel":null,"textBlock":null}""")]
    [InlineData("""{"name":"n","description":"d","idLangKnown":1,"idLangLearning":2,"proficiencyLevel":null}""")]
    [InlineData("""{"name":null,"description":"d","idLangKnown":1,"idLangLearning":2,"proficiencyLevel":null,"textBlock":"t"}""")]
    [InlineData("""{"name":"n","description":"d","idLangKnown":"pl","idLangLearning":2,"proficiencyLevel":null,"textBlock":"t"}""")]
    [InlineData("""{}""")]
    [InlineData("")]
    public async Task Generate_rejects_malformed_body(string json)
    {
        await AssertProblem<InvalidRequest>(await SendJson(Factory.CreateUserClient(), HttpMethod.Post, Url, json));
    }
}
