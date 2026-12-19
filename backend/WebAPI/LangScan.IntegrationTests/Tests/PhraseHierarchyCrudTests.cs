using LangScan.Domain.Config;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.IntegrationTests.Infrastructure;
using LangScan.Infrastructure.Socket.Controllers.Phrases.Dto;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Http.Json;
using System.Threading.Tasks;
using Xunit;

namespace LangScan.IntegrationTests.Tests;

public class PhraseHierarchyCrudTests(LangScanFactory factory) : ApiTest(factory)
{
    private const string Url = "api/phrase-hierarchies";

    private async Task<(HttpClient Client, long UserId)> NewUser()
    {
        var client = Factory.CreateUserClient();
        return (client, (await GetAccount(client)).Id);
    }

    // GET all

    [Fact]
    public async Task New_user_has_no_hierarchies()
    {
        Assert.Empty(await GetAllHierarchies(Factory.CreateUserClient()));
    }

    [Fact]
    public async Task Get_all_returns_only_own_hierarchies_with_phrases()
    {
        var client = Factory.CreateUserClient();
        var first = await CreateHierarchy(client, phraseCount: 1);
        var second = await CreateHierarchy(client, phraseCount: 3);
        await CreateHierarchy(Factory.CreateUserClient());

        var all = await GetAllHierarchies(client);

        Assert.Equal([first.PhraseGroup.Id, second.PhraseGroup.Id], all.Select(h => h.PhraseGroup.Id).Order());
        Assert.Single(all.Single(h => h.PhraseGroup.Id == first.PhraseGroup.Id).Phrases);
        Assert.Equal(3, all.Single(h => h.PhraseGroup.Id == second.PhraseGroup.Id).Phrases.Count());
    }

    // POST

    [Fact]
    public async Task Post_creates_hierarchy_and_assigns_ids()
    {
        var (client, userId) = await NewUser();
        var request = NewHierarchy(userId, phraseCount: 3);

        var created = await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, request));

        Assert.True(created.PhraseGroup.Id > 0);
        Assert.Equal(request.PhraseGroup with { Id = created.PhraseGroup.Id }, created.PhraseGroup);
        Assert.Equal(3, created.Phrases.Count());
        Assert.All(created.Phrases, p => Assert.True(p.Id > 0));
        Assert.All(created.Phrases, p => Assert.Equal(created.PhraseGroup.Id, p.IdPhraseGroup));
        Assert.Equal(3, created.Phrases.Select(p => p.Id).Distinct().Count());
        Assert.Equal(
            request.Phrases.Select(p => (p.WordKnown, p.WordLearning, p.DefinitionKnown, p.DefinitionLearning)),
            created.Phrases.Select(p => (p.WordKnown, p.WordLearning, p.DefinitionKnown, p.DefinitionLearning)));
    }

    [Fact]
    public async Task Post_result_equals_what_get_returns()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client, phraseCount: 2);

        var fetched = await TryGetHierarchy(client, created.PhraseGroup.Id);

        Assert.NotNull(fetched);
        Assert.Equal(created.PhraseGroup, fetched.PhraseGroup);
        Assert.Equal(created.Phrases.OrderBy(p => p.Id), fetched.Phrases.OrderBy(p => p.Id));
    }

    [Fact]
    public async Task Post_with_no_phrases_creates_empty_hierarchy()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client, phraseCount: 0);

        Assert.Empty(created.Phrases);
        Assert.Empty((await TryGetHierarchy(client, created.PhraseGroup.Id))!.Phrases);
    }

    [Fact]
    public async Task Post_ignores_client_supplied_group_id_and_phrase_references()
    {
        var (client, userId) = await NewUser();
        var victimClient = Factory.CreateUserClient();
        var victim = await CreateHierarchy(victimClient);
        var request = NewHierarchy(userId) with
        {
            PhraseGroup = NewHierarchy(userId).PhraseGroup with { Id = victim.PhraseGroup.Id },
            Phrases = [NewPhrase("a", idPhraseGroup: victim.PhraseGroup.Id)]
        };

        var created = await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, request));

        Assert.NotEqual(victim.PhraseGroup.Id, created.PhraseGroup.Id);
        Assert.Equal(created.PhraseGroup.Id, created.Phrases.Single().IdPhraseGroup);
        var victimAfter = (await TryGetHierarchy(victimClient, victim.PhraseGroup.Id))!;
        Assert.Equal(victim.PhraseGroup, victimAfter.PhraseGroup);
        Assert.Equal(victim.Phrases.OrderBy(p => p.Id), victimAfter.Phrases.OrderBy(p => p.Id));
    }

    [Fact]
    public async Task Post_ignores_client_supplied_phrase_ids()
    {
        var (client, userId) = await NewUser();
        var victimClient = Factory.CreateUserClient();
        var victim = await CreateHierarchy(victimClient, phraseCount: 1);
        long victimPhraseId = victim.Phrases.Single().Id;

        var request = NewHierarchy(userId, phraseCount: 0) with { Phrases = [NewPhrase("a", id: victimPhraseId)] };
        var created = await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, request));

        Assert.NotEqual(victimPhraseId, created.Phrases.Single().Id);
        Assert.Equal(victim.Phrases.Single(), (await TryGetHierarchy(victimClient, victim.PhraseGroup.Id))!.Phrases.Single());
    }

    [Fact]
    public async Task Post_with_unused_explicit_phrase_id_does_not_break_later_inserts()
    {
        var (client, userId) = await NewUser();

        var request = NewHierarchy(userId, phraseCount: 0) with { Phrases = [NewPhrase("a", id: 900_000_000)] };
        await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, request));

        // Further inserts (by anyone) must still get fresh ids
        await CreateHierarchy(Factory.CreateUserClient(), phraseCount: 3);
    }

    [Fact]
    public async Task Post_for_another_user_returns_400()
    {
        var (client, _) = await NewUser();
        var (_, otherUserId) = await NewUser();

        await AssertProblem<InvalidUserReference>(await client.PostAsJsonAsync(Url, NewHierarchy(otherUserId)));
        Assert.Empty(await GetAllHierarchies(client));
    }

    [Theory]
    [InlineData(0L)]
    [InlineData(-1L)]
    [InlineData(long.MaxValue)]
    public async Task Post_with_invalid_user_reference_returns_400(long idUser)
    {
        var (client, _) = await NewUser();
        await AssertProblem<InvalidUserReference>(await client.PostAsJsonAsync(Url, NewHierarchy(idUser)));
    }

    [Theory]
    [InlineData(MissingLanguage, Spanish)]
    [InlineData(Polish, MissingLanguage)]
    [InlineData(MissingLanguage, MissingLanguage)]
    [InlineData(0L, Spanish)]
    [InlineData(-1L, Spanish)]
    public async Task Post_with_missing_language_returns_404(long known, long learning)
    {
        var (client, userId) = await NewUser();

        await AssertProblem<LanguageNotFound>(await client.PostAsJsonAsync(Url, NewHierarchy(userId, known: known, learning: learning)));
        Assert.Empty(await GetAllHierarchies(client));
    }

    [Fact]
    public async Task Post_with_same_known_and_learning_language_is_allowed()
    {
        var (client, userId) = await NewUser();
        await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, NewHierarchy(userId, known: English, learning: English)));
    }

    [Theory]
    [InlineData("A1")]
    [InlineData("A2")]
    [InlineData("B1")]
    [InlineData("B2")]
    [InlineData("C1")]
    [InlineData("C2")]
    [InlineData(null)]
    public async Task Post_accepts_valid_proficiency_levels(string? level)
    {
        var (client, userId) = await NewUser();
        var created = await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, NewHierarchy(userId, proficiency: level)));

        Assert.Equal(level, created.PhraseGroup.ProficiencyLevel);
    }

    [Theory]
    [InlineData("a1")]
    [InlineData("D1")]
    [InlineData("A3")]
    [InlineData("B1 ")]
    [InlineData(" B1")]
    [InlineData("B1B2")]
    [InlineData("")]
    public async Task Post_rejects_invalid_proficiency_levels(string level)
    {
        var (client, userId) = await NewUser();
        await AssertProblem<InvalidRequest>(await client.PostAsJsonAsync(Url, NewHierarchy(userId, proficiency: level)));
    }

    [Fact]
    public async Task Post_accepts_fields_at_max_length()
    {
        var (client, userId) = await NewUser();
        string word = new('w', Const.LEN_4095);
        var request = NewHierarchy(userId, phraseCount: 0,
            name: new string('n', Const.LEN_255),
            description: new string('d', Const.LEN_65535)) with
        {
            Phrases = [new PhraseDto(0, 0, word, word, word, word)]
        };

        var created = await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, request));
        var fetched = (await TryGetHierarchy(client, created.PhraseGroup.Id))!;

        Assert.Equal(request.PhraseGroup.Name, fetched.PhraseGroup.Name);
        Assert.Equal(request.PhraseGroup.Description, fetched.PhraseGroup.Description);
        Assert.Equal(word, fetched.Phrases.Single().DefinitionLearning);
    }

    public static TheoryData<string> OverLengthFields => new()
    {
        "name", "description", "wordKnown", "wordLearning", "definitionKnown", "definitionLearning"
    };

    [Theory]
    [MemberData(nameof(OverLengthFields))]
    public async Task Post_rejects_fields_over_max_length(string field)
    {
        var (client, userId) = await NewUser();
        var request = NewHierarchy(userId, phraseCount: 1);
        var group = request.PhraseGroup;
        var phrase = request.Phrases.Single();
        string tooLong4095 = new('x', Const.LEN_4095 + 1);

        request = field switch
        {
            "name" => request with { PhraseGroup = group with { Name = new string('x', Const.LEN_255 + 1) } },
            "description" => request with { PhraseGroup = group with { Description = new string('x', Const.LEN_65535 + 1) } },
            "wordKnown" => request with { Phrases = [phrase with { WordKnown = tooLong4095 }] },
            "wordLearning" => request with { Phrases = [phrase with { WordLearning = tooLong4095 }] },
            "definitionKnown" => request with { Phrases = [phrase with { DefinitionKnown = tooLong4095 }] },
            "definitionLearning" => request with { Phrases = [phrase with { DefinitionLearning = tooLong4095 }] },
            _ => request
        };

        await AssertProblem<InvalidRequest>(await client.PostAsJsonAsync(Url, request));
        Assert.Empty(await GetAllHierarchies(client));
    }

    [Theory]
    [InlineData("""{"phraseGroup":null,"phrases":[]}""")]
    [InlineData("""{"phrases":[]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":null}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"}}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":null,"description":"d"},"phrases":[]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":null},"phrases":[]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":[null]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":[{"id":0,"idPhraseGroup":0,"wordKnown":null,"wordLearning":"b","definitionKnown":"c","definitionLearning":"d"}]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":[{"id":0,"idPhraseGroup":0,"wordKnown":"a","wordLearning":null,"definitionKnown":"c","definitionLearning":"d"}]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":[{"id":0,"idPhraseGroup":0,"wordKnown":"a","wordLearning":"b","definitionKnown":null,"definitionLearning":"d"}]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":[{"id":0,"idPhraseGroup":0,"wordKnown":"a","wordLearning":"b","definitionKnown":"c","definitionLearning":null}]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":"x","idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":[]}""")]
    [InlineData("""{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":{}}""")]
    [InlineData("""[]""")]
    [InlineData("""{""")]
    [InlineData("")]
    public async Task Post_rejects_malformed_body(string json)
    {
        var (client, _) = await NewUser();

        await AssertProblem<InvalidRequest>(await SendJson(client, HttpMethod.Post, Url, json));
        Assert.Empty(await GetAllHierarchies(client));
    }

    [Fact]
    public async Task Post_preserves_unicode_and_special_characters()
    {
        var (client, userId) = await NewUser();
        const string text = "Zażółć gęślą jaźń 🐈 漢字 \"quotes\" 'apos' `ticks` <tag> \\ \t\n NULL; DROP TABLE users;--";
        var request = NewHierarchy(userId, phraseCount: 0, name: "名前 🐈", description: text) with
        {
            Phrases = [new PhraseDto(0, 0, text, text, text, text)]
        };

        var created = await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, request));
        var fetched = (await TryGetHierarchy(client, created.PhraseGroup.Id))!;

        Assert.Equal("名前 🐈", fetched.PhraseGroup.Name);
        Assert.Equal(text, fetched.PhraseGroup.Description);
        Assert.Equal(new PhraseDto(0, 0, text, text, text, text), fetched.Phrases.Single() with { Id = 0, IdPhraseGroup = 0 });
    }

    [Fact]
    public async Task Post_accepts_empty_strings()
    {
        var (client, userId) = await NewUser();
        var request = NewHierarchy(userId, phraseCount: 0, name: "", description: "") with
        {
            Phrases = [new PhraseDto(0, 0, "", "", "", "")]
        };

        await AssertOk<PhraseHierarchyDto>(await client.PostAsJsonAsync(Url, request));
    }

    // GET by id

    [Theory]
    [InlineData(0L)]
    [InlineData(-1L)]
    [InlineData(MissingId)]
    public async Task Get_missing_hierarchy_returns_404(long id)
    {
        await AssertProblem<PhraseHierarchyNotFound>(await Factory.CreateUserClient().GetAsync($"{Url}/{id}"));
    }

    [Fact]
    public async Task Get_hierarchy_of_another_user_returns_404()
    {
        var foreign = await CreateHierarchy(Factory.CreateUserClient());
        await AssertProblem<PhraseHierarchyNotFound>(await Factory.CreateUserClient().GetAsync($"{Url}/{foreign.PhraseGroup.Id}"));
    }

    [Theory]
    [InlineData("abc")]
    [InlineData("1.5")]
    [InlineData("99999999999999999999")]
    public async Task Get_with_non_numeric_id_returns_400(string id)
    {
        await AssertProblem<InvalidRequest>(await Factory.CreateUserClient().GetAsync($"{Url}/{id}"));
    }

    // DELETE

    [Fact]
    public async Task Delete_removes_hierarchy_with_its_phrases()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client, phraseCount: 2);

        await AssertStatus(await client.DeleteAsync($"{Url}/{created.PhraseGroup.Id}"), HttpStatusCode.NoContent);

        Assert.Null(await TryGetHierarchy(client, created.PhraseGroup.Id));
        Assert.Empty(await GetAllHierarchies(client));

        foreach (var phrase in created.Phrases)
        {
            var response = await Patch(client, $"{Url}/phrases/{phrase.Id}", new PhrasePatchDto("a", "b", "c", "d"));
            await AssertProblem<PhraseHierarchyNotFound>(response);
        }
    }

    [Fact]
    public async Task Delete_leaves_other_hierarchies_untouched()
    {
        var client = Factory.CreateUserClient();
        var deleted = await CreateHierarchy(client);
        var kept = await CreateHierarchy(client);

        await AssertStatus(await client.DeleteAsync($"{Url}/{deleted.PhraseGroup.Id}"), HttpStatusCode.NoContent);

        Assert.Equal([kept.PhraseGroup.Id], (await GetAllHierarchies(client)).Select(h => h.PhraseGroup.Id));
    }

    [Theory]
    [InlineData(0L)]
    [InlineData(-1L)]
    [InlineData(MissingId)]
    public async Task Delete_missing_hierarchy_is_idempotent(long id)
    {
        await AssertStatus(await Factory.CreateUserClient().DeleteAsync($"{Url}/{id}"), HttpStatusCode.NoContent);
    }

    [Fact]
    public async Task Delete_twice_returns_204_both_times()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client);

        await AssertStatus(await client.DeleteAsync($"{Url}/{created.PhraseGroup.Id}"), HttpStatusCode.NoContent);
        await AssertStatus(await client.DeleteAsync($"{Url}/{created.PhraseGroup.Id}"), HttpStatusCode.NoContent);
    }

    [Fact]
    public async Task Delete_hierarchy_of_another_user_does_nothing()
    {
        var owner = Factory.CreateUserClient();
        var created = await CreateHierarchy(owner);

        await AssertStatus(await Factory.CreateUserClient().DeleteAsync($"{Url}/{created.PhraseGroup.Id}"), HttpStatusCode.NoContent);

        Assert.NotNull(await TryGetHierarchy(owner, created.PhraseGroup.Id));
    }

    [Fact]
    public async Task Delete_with_non_numeric_id_returns_400()
    {
        await AssertProblem<InvalidRequest>(await Factory.CreateUserClient().DeleteAsync($"{Url}/abc"));
    }
}
