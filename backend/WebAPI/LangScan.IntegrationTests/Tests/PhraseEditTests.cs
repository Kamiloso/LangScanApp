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

public class PhraseEditTests(LangScanFactory factory) : ApiTest(factory)
{
    private const string GroupsUrl = "api/phrase-hierarchies/phrase-groups";
    private const string PhrasesUrl = "api/phrase-hierarchies/phrases";

    private static readonly PhraseGroupPatchDto GroupPatch = new("C2", "Renamed", "New description");
    private static readonly PhrasePatchDto PhrasePatch = new("dog", "perro", "an animal", "un animal");

    // PATCH phrase group

    [Fact]
    public async Task Patch_group_updates_only_mutable_fields()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client);

        var patched = await AssertOk<PhraseGroupDto>(await Patch(client, $"{GroupsUrl}/{created.PhraseGroup.Id}", GroupPatch));
        var fetched = (await TryGetHierarchy(client, created.PhraseGroup.Id))!;

        var expected = created.PhraseGroup with { ProficiencyLevel = "C2", Name = "Renamed", Description = "New description" };
        Assert.Equal(expected, patched);
        Assert.Equal(expected, fetched.PhraseGroup);
        Assert.Equal(created.Phrases.OrderBy(p => p.Id), fetched.Phrases.OrderBy(p => p.Id));
    }

    [Fact]
    public async Task Patch_group_can_clear_proficiency_level()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client);

        var patched = await AssertOk<PhraseGroupDto>(await Patch(client, $"{GroupsUrl}/{created.PhraseGroup.Id}", GroupPatch with { ProficiencyLevel = null }));

        Assert.Null(patched.ProficiencyLevel);
    }

    [Fact]
    public async Task Patch_group_ignores_attempts_to_change_owner_or_languages()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client);

        var response = await SendJson(client, HttpMethod.Patch, $"{GroupsUrl}/{created.PhraseGroup.Id}",
            """{"proficiencyLevel":null,"name":"n","description":"d","idUser":1,"idLanguageKnown":6,"idLanguageLearning":6,"id":1}""");
        var patched = await AssertOk<PhraseGroupDto>(response);

        Assert.Equal((created.PhraseGroup.Id, created.PhraseGroup.IdUser, created.PhraseGroup.IdLanguageKnown, created.PhraseGroup.IdLanguageLearning),
            (patched.Id, patched.IdUser, patched.IdLanguageKnown, patched.IdLanguageLearning));
    }

    [Fact]
    public async Task Patch_group_of_another_user_returns_404_and_changes_nothing()
    {
        var owner = Factory.CreateUserClient();
        var created = await CreateHierarchy(owner);

        await AssertProblem<PhraseHierarchyNotFound>(await Patch(Factory.CreateUserClient(), $"{GroupsUrl}/{created.PhraseGroup.Id}", GroupPatch));

        Assert.Equal(created.PhraseGroup, (await TryGetHierarchy(owner, created.PhraseGroup.Id))!.PhraseGroup);
    }

    [Theory]
    [InlineData(0L)]
    [InlineData(-1L)]
    [InlineData(MissingId)]
    public async Task Patch_missing_group_returns_404(long id)
    {
        await AssertProblem<PhraseHierarchyNotFound>(await Patch(Factory.CreateUserClient(), $"{GroupsUrl}/{id}", GroupPatch));
    }

    [Fact]
    public async Task Patch_deleted_group_returns_404()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client);
        await client.DeleteAsync($"api/phrase-hierarchies/{created.PhraseGroup.Id}");

        await AssertProblem<PhraseHierarchyNotFound>(await Patch(client, $"{GroupsUrl}/{created.PhraseGroup.Id}", GroupPatch));
    }

    [Theory]
    [InlineData("""{"proficiencyLevel":"X9","name":"n","description":"d"}""")]
    [InlineData("""{"proficiencyLevel":"","name":"n","description":"d"}""")]
    [InlineData("""{"proficiencyLevel":null,"name":null,"description":"d"}""")]
    [InlineData("""{"proficiencyLevel":null,"name":"n","description":null}""")]
    [InlineData("""{"proficiencyLevel":null,"description":"d"}""")]
    [InlineData("""{}""")]
    [InlineData("""{""")]
    public async Task Patch_group_rejects_invalid_body(string json)
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client);

        await AssertProblem<InvalidRequest>(await SendJson(client, HttpMethod.Patch, $"{GroupsUrl}/{created.PhraseGroup.Id}", json));

        Assert.Equal(created.PhraseGroup, (await TryGetHierarchy(client, created.PhraseGroup.Id))!.PhraseGroup);
    }

    [Fact]
    public async Task Patch_group_rejects_fields_over_max_length()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client);
        string url = $"{GroupsUrl}/{created.PhraseGroup.Id}";

        await AssertProblem<InvalidRequest>(await Patch(client, url, GroupPatch with { Name = new string('x', Const.LEN_255 + 1) }));
        await AssertProblem<InvalidRequest>(await Patch(client, url, GroupPatch with { Description = new string('x', Const.LEN_65535 + 1) }));
        await AssertOk<PhraseGroupDto>(await Patch(client, url, GroupPatch with { Name = new string('x', Const.LEN_255), Description = new string('x', Const.LEN_65535) }));
    }

    [Fact]
    public async Task Patch_group_with_non_numeric_id_returns_400()
    {
        await AssertProblem<InvalidRequest>(await Patch(Factory.CreateUserClient(), $"{GroupsUrl}/abc", GroupPatch));
    }

    // PATCH phrase

    [Fact]
    public async Task Patch_phrase_updates_only_that_phrase()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client, phraseCount: 2);
        var target = created.Phrases.First();
        var untouched = created.Phrases.Last();

        var patched = await AssertOk<PhraseDto>(await Patch(client, $"{PhrasesUrl}/{target.Id}", PhrasePatch));
        var fetched = (await TryGetHierarchy(client, created.PhraseGroup.Id))!;

        var expected = target with { WordKnown = "dog", WordLearning = "perro", DefinitionKnown = "an animal", DefinitionLearning = "un animal" };
        Assert.Equal(expected, patched);
        Assert.Equal(expected, fetched.Phrases.Single(p => p.Id == target.Id));
        Assert.Equal(untouched, fetched.Phrases.Single(p => p.Id == untouched.Id));
        Assert.Equal(created.PhraseGroup, fetched.PhraseGroup);
    }

    [Fact]
    public async Task Patch_phrase_cannot_move_it_to_another_group()
    {
        var client = Factory.CreateUserClient();
        var source = await CreateHierarchy(client, phraseCount: 1);
        var target = await CreateHierarchy(client, phraseCount: 0);
        var phrase = source.Phrases.Single();

        var response = await SendJson(client, HttpMethod.Patch, $"{PhrasesUrl}/{phrase.Id}",
            $$"""{"wordKnown":"a","wordLearning":"b","definitionKnown":"c","definitionLearning":"d","idPhraseGroup":{{target.PhraseGroup.Id}}}""");
        var patched = await AssertOk<PhraseDto>(response);

        Assert.Equal(source.PhraseGroup.Id, patched.IdPhraseGroup);
        Assert.Empty((await TryGetHierarchy(client, target.PhraseGroup.Id))!.Phrases);
    }

    [Fact]
    public async Task Patch_phrase_of_another_user_returns_404_and_changes_nothing()
    {
        var owner = Factory.CreateUserClient();
        var created = await CreateHierarchy(owner, phraseCount: 1);
        var phrase = created.Phrases.Single();

        await AssertProblem<PhraseHierarchyNotFound>(await Patch(Factory.CreateUserClient(), $"{PhrasesUrl}/{phrase.Id}", PhrasePatch));

        Assert.Equal(phrase, (await TryGetHierarchy(owner, created.PhraseGroup.Id))!.Phrases.Single());
    }

    [Theory]
    [InlineData(0L)]
    [InlineData(-1L)]
    [InlineData(MissingId)]
    public async Task Patch_missing_phrase_returns_404(long id)
    {
        await AssertProblem<PhraseHierarchyNotFound>(await Patch(Factory.CreateUserClient(), $"{PhrasesUrl}/{id}", PhrasePatch));
    }

    [Theory]
    [InlineData("""{"wordKnown":null,"wordLearning":"b","definitionKnown":"c","definitionLearning":"d"}""")]
    [InlineData("""{"wordKnown":"a","wordLearning":null,"definitionKnown":"c","definitionLearning":"d"}""")]
    [InlineData("""{"wordKnown":"a","wordLearning":"b","definitionKnown":null,"definitionLearning":"d"}""")]
    [InlineData("""{"wordKnown":"a","wordLearning":"b","definitionKnown":"c","definitionLearning":null}""")]
    [InlineData("""{"wordLearning":"b"}""")]
    [InlineData("""{}""")]
    [InlineData("""[1]""")]
    public async Task Patch_phrase_rejects_invalid_body(string json)
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client, phraseCount: 1);
        var phrase = created.Phrases.Single();

        await AssertProblem<InvalidRequest>(await SendJson(client, HttpMethod.Patch, $"{PhrasesUrl}/{phrase.Id}", json));

        Assert.Equal(phrase, (await TryGetHierarchy(client, created.PhraseGroup.Id))!.Phrases.Single());
    }

    [Fact]
    public async Task Patch_phrase_enforces_max_lengths()
    {
        var client = Factory.CreateUserClient();
        var phrase = (await CreateHierarchy(client, phraseCount: 1)).Phrases.Single();
        string url = $"{PhrasesUrl}/{phrase.Id}";
        string max = new('x', Const.LEN_4095);
        string over = new('x', Const.LEN_4095 + 1);

        await AssertOk<PhraseDto>(await Patch(client, url, new PhrasePatchDto(max, max, max, max)));
        await AssertProblem<InvalidRequest>(await Patch(client, url, PhrasePatch with { WordKnown = over }));
        await AssertProblem<InvalidRequest>(await Patch(client, url, PhrasePatch with { WordLearning = over }));
        await AssertProblem<InvalidRequest>(await Patch(client, url, PhrasePatch with { DefinitionKnown = over }));
        await AssertProblem<InvalidRequest>(await Patch(client, url, PhrasePatch with { DefinitionLearning = over }));
    }

    // POST phrase

    [Fact]
    public async Task Post_phrase_adds_it_to_own_group()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client, phraseCount: 1);

        var phrase = await AssertOk<PhraseDto>(await client.PostAsJsonAsync(PhrasesUrl, NewPhrase("nuevo", idPhraseGroup: created.PhraseGroup.Id)));
        var fetched = (await TryGetHierarchy(client, created.PhraseGroup.Id))!;

        Assert.True(phrase.Id > 0);
        Assert.Equal(created.PhraseGroup.Id, phrase.IdPhraseGroup);
        Assert.Equal(NewPhrase("nuevo", id: phrase.Id, idPhraseGroup: created.PhraseGroup.Id), phrase);
        Assert.Contains(phrase, fetched.Phrases);
        Assert.Equal(2, fetched.Phrases.Count());
    }

    [Fact]
    public async Task Post_phrase_ignores_client_supplied_id()
    {
        var client = Factory.CreateUserClient();
        var victimClient = Factory.CreateUserClient();
        var victim = await CreateHierarchy(victimClient, phraseCount: 1);
        var group = await CreateHierarchy(client, phraseCount: 0);

        var phrase = await AssertOk<PhraseDto>(await client.PostAsJsonAsync(PhrasesUrl,
            NewPhrase("x", id: victim.Phrases.Single().Id, idPhraseGroup: group.PhraseGroup.Id)));

        Assert.NotEqual(victim.Phrases.Single().Id, phrase.Id);
        Assert.Equal(victim.Phrases.Single(), (await TryGetHierarchy(victimClient, victim.PhraseGroup.Id))!.Phrases.Single());
    }

    [Fact]
    public async Task Post_phrase_to_group_of_another_user_returns_404()
    {
        var owner = Factory.CreateUserClient();
        var created = await CreateHierarchy(owner, phraseCount: 1);

        await AssertProblem<PhraseHierarchyNotFound>(await Factory.CreateUserClient().PostAsJsonAsync(PhrasesUrl, NewPhrase(idPhraseGroup: created.PhraseGroup.Id)));

        Assert.Single((await TryGetHierarchy(owner, created.PhraseGroup.Id))!.Phrases);
    }

    [Theory]
    [InlineData(0L)]
    [InlineData(-1L)]
    [InlineData(MissingId)]
    public async Task Post_phrase_to_missing_group_returns_404(long idPhraseGroup)
    {
        await AssertProblem<PhraseHierarchyNotFound>(await Factory.CreateUserClient().PostAsJsonAsync(PhrasesUrl, NewPhrase(idPhraseGroup: idPhraseGroup)));
    }

    [Theory]
    [InlineData("""{"id":0,"idPhraseGroup":1,"wordKnown":null,"wordLearning":"b","definitionKnown":"c","definitionLearning":"d"}""")]
    [InlineData("""{"id":0,"idPhraseGroup":1,"wordKnown":"a","wordLearning":null,"definitionKnown":"c","definitionLearning":"d"}""")]
    [InlineData("""{"id":0,"idPhraseGroup":1,"wordKnown":"a","wordLearning":"b","definitionKnown":null,"definitionLearning":"d"}""")]
    [InlineData("""{"id":0,"idPhraseGroup":1,"wordKnown":"a","wordLearning":"b","definitionKnown":"c","definitionLearning":null}""")]
    [InlineData("""{"id":0,"idPhraseGroup":"one","wordKnown":"a","wordLearning":"b","definitionKnown":"c","definitionLearning":"d"}""")]
    [InlineData("""{}""")]
    [InlineData("")]
    public async Task Post_phrase_rejects_invalid_body(string json)
    {
        await AssertProblem<InvalidRequest>(await SendJson(Factory.CreateUserClient(), HttpMethod.Post, PhrasesUrl, json));
    }

    // DELETE phrase

    [Fact]
    public async Task Delete_phrase_removes_only_that_phrase()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client, phraseCount: 2);
        var deleted = created.Phrases.First();

        var response = await client.DeleteAsync($"{PhrasesUrl}/{deleted.Id}");
        await AssertStatus(response, HttpStatusCode.NoContent);
        Assert.Empty(await response.Content.ReadAsByteArrayAsync());

        var fetched = (await TryGetHierarchy(client, created.PhraseGroup.Id))!;
        Assert.Equal([created.Phrases.Last()], fetched.Phrases);
    }

    [Fact]
    public async Task Delete_last_phrase_keeps_the_group()
    {
        var client = Factory.CreateUserClient();
        var created = await CreateHierarchy(client, phraseCount: 1);

        await AssertStatus(await client.DeleteAsync($"{PhrasesUrl}/{created.Phrases.Single().Id}"), HttpStatusCode.NoContent);

        Assert.Empty((await TryGetHierarchy(client, created.PhraseGroup.Id))!.Phrases);
    }

    [Fact]
    public async Task Delete_phrase_of_another_user_does_nothing()
    {
        var owner = Factory.CreateUserClient();
        var created = await CreateHierarchy(owner, phraseCount: 1);

        await AssertStatus(await Factory.CreateUserClient().DeleteAsync($"{PhrasesUrl}/{created.Phrases.Single().Id}"), HttpStatusCode.NoContent);

        Assert.Single((await TryGetHierarchy(owner, created.PhraseGroup.Id))!.Phrases);
    }

    [Theory]
    [InlineData(0L)]
    [InlineData(-1L)]
    [InlineData(MissingId)]
    public async Task Delete_missing_phrase_is_idempotent(long id)
    {
        await AssertStatus(await Factory.CreateUserClient().DeleteAsync($"{PhrasesUrl}/{id}"), HttpStatusCode.NoContent);
    }

    [Fact]
    public async Task Delete_phrase_twice_returns_204_both_times()
    {
        var client = Factory.CreateUserClient();
        var phrase = (await CreateHierarchy(client, phraseCount: 1)).Phrases.Single();

        await AssertStatus(await client.DeleteAsync($"{PhrasesUrl}/{phrase.Id}"), HttpStatusCode.NoContent);
        await AssertStatus(await client.DeleteAsync($"{PhrasesUrl}/{phrase.Id}"), HttpStatusCode.NoContent);
    }
}
