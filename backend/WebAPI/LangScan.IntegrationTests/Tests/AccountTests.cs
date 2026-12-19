using LangScan.Domain.Config;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.IntegrationTests.Infrastructure;
using LangScan.Infrastructure.Socket.Controllers.Accounts.Dto;
using System.Linq;
using System.Net.Http;
using System.Threading.Tasks;
using Xunit;

namespace LangScan.IntegrationTests.Tests;

public class AccountTests(LangScanFactory factory) : ApiTest(factory)
{
    private const string Url = "api/account/animal";

    private static AccountPatchDto ValidPatch(string food = "AABA") => new(
        AnimalTimestamp: 1_700_000_000_000,
        Thirst: 0.25,
        Hunger: 0.5,
        Boredom: 0.75,
        OwnerTimestamp: 1_700_000_000_001,
        Money: 42,
        Food: food);

    [Fact]
    public async Task New_account_has_default_values()
    {
        string email = LangScanFactory.NewEmail();
        var account = await GetAccount(Factory.CreateUserClient(email));

        Assert.True(account.Id > 0);
        Assert.Equal(email, account.Email);
        Assert.Equal(0, account.AnimalTimestamp);
        Assert.Equal(0.0, account.Thirst);
        Assert.Equal(0.0, account.Hunger);
        Assert.Equal(0.0, account.Boredom);
        Assert.Equal(0, account.OwnerTimestamp);
        Assert.Equal(0, account.Money);
        Assert.Equal("", account.Food);
    }

    [Fact]
    public async Task Patch_updates_all_fields_and_persists()
    {
        var client = Factory.CreateUserClient();
        var before = await GetAccount(client);
        var patch = ValidPatch();

        var returned = await AssertOk<AccountDto>(await Patch(client, Url, patch));
        var reloaded = await GetAccount(client);

        var expected = new AccountDto(before.Id, before.Email, patch.AnimalTimestamp, patch.Thirst, patch.Hunger,
            patch.Boredom, patch.OwnerTimestamp, patch.Money, patch.Food);

        Assert.Equal(expected, returned);
        Assert.Equal(expected, reloaded);
    }

    [Fact]
    public async Task Patch_does_not_affect_other_accounts()
    {
        var client = Factory.CreateUserClient();
        var other = Factory.CreateUserClient();
        var otherBefore = await GetAccount(other);

        await AssertOk<AccountDto>(await Patch(client, Url, ValidPatch()));

        Assert.Equal(otherBefore, await GetAccount(other));
    }

    [Fact]
    public async Task Last_patch_wins()
    {
        var client = Factory.CreateUserClient();

        await AssertOk<AccountDto>(await Patch(client, Url, ValidPatch("A")));
        await AssertOk<AccountDto>(await Patch(client, Url, ValidPatch("B")));

        Assert.Equal("B", (await GetAccount(client)).Food);
    }

    [Fact]
    public async Task Patch_accepts_extreme_numeric_values()
    {
        var client = Factory.CreateUserClient();
        var patch = new AccountPatchDto(long.MinValue, double.MinValue, double.MaxValue, double.Epsilon, long.MaxValue, long.MinValue, "");

        await AssertOk<AccountDto>(await Patch(client, Url, patch));
        var reloaded = await GetAccount(client);

        Assert.Equal(
            (patch.AnimalTimestamp, patch.Thirst, patch.Hunger, patch.Boredom, patch.OwnerTimestamp, patch.Money, patch.Food),
            (reloaded.AnimalTimestamp, reloaded.Thirst, reloaded.Hunger, reloaded.Boredom, reloaded.OwnerTimestamp, reloaded.Money, reloaded.Food));
    }

    [Fact]
    public async Task Patch_accepts_food_at_max_length()
    {
        var client = Factory.CreateUserClient();
        string food = new('A', Const.LEN_65535);

        await AssertOk<AccountDto>(await Patch(client, Url, ValidPatch(food)));

        Assert.Equal(food, (await GetAccount(client)).Food);
    }

    [Fact]
    public async Task Patch_rejects_food_over_max_length()
    {
        var client = Factory.CreateUserClient();

        await AssertProblem<InvalidRequest>(await Patch(client, Url, ValidPatch(new string('A', Const.LEN_65535 + 1))));
        Assert.Equal("", (await GetAccount(client)).Food);
    }

    [Fact]
    public async Task Patch_preserves_unicode_food()
    {
        var client = Factory.CreateUserClient();
        const string food = "ŻÓŁĆ🍎🍌漢字";

        await AssertOk<AccountDto>(await Patch(client, Url, ValidPatch(food)));

        Assert.Equal(food, (await GetAccount(client)).Food);
    }

    [Theory]
    [InlineData("""{"animalTimestamp":1,"thirst":0,"hunger":0,"boredom":0,"ownerTimestamp":1,"money":0,"food":null}""")]
    [InlineData("""{"animalTimestamp":1,"thirst":0,"hunger":0,"boredom":0,"ownerTimestamp":1,"money":0}""")]
    [InlineData("""{"animalTimestamp":1,"thirst":"NaN","hunger":0,"boredom":0,"ownerTimestamp":1,"money":0,"food":""}""")]
    [InlineData("""{"animalTimestamp":1,"thirst":"Infinity","hunger":0,"boredom":0,"ownerTimestamp":1,"money":0,"food":""}""")]
    [InlineData("""{"animalTimestamp":1,"thirst":1e400,"hunger":0,"boredom":0,"ownerTimestamp":1,"money":0,"food":""}""")]
    [InlineData("""{"animalTimestamp":1.5,"thirst":0,"hunger":0,"boredom":0,"ownerTimestamp":1,"money":0,"food":""}""")]
    [InlineData("""{"animalTimestamp":1,"thirst":0,"hunger":0,"boredom":0,"ownerTimestamp":1,"money":99999999999999999999,"food":""}""")]
    [InlineData("""{"animalTimestamp":"abc","thirst":0,"hunger":0,"boredom":0,"ownerTimestamp":1,"money":0,"food":""}""")]
    [InlineData("""{"animalTimestamp":1,"thirst":0,"hunger":0,"boredom":0,"ownerTimestamp":1,"money":0,"food":123}""")]
    [InlineData("""{}""")]
    [InlineData("""[]""")]
    [InlineData("""null""")]
    [InlineData("""{"animalTimestamp":1,""")]
    [InlineData("")]
    public async Task Patch_rejects_invalid_body(string json)
    {
        var client = Factory.CreateUserClient();
        var before = await GetAccount(client);

        await AssertProblem<InvalidRequest>(await SendJson(client, HttpMethod.Patch, Url, json));
        Assert.Equal(before, await GetAccount(client));
    }

    [Fact]
    public async Task Patch_with_unsupported_content_type_returns_415()
    {
        var client = Factory.CreateUserClient();
        var response = await client.PatchAsync(Url, new StringContent("food=A", System.Text.Encoding.UTF8, "text/plain"));

        await AssertStatus(response, System.Net.HttpStatusCode.UnsupportedMediaType);
    }

    [Fact]
    public async Task Concurrent_patches_leave_a_consistent_state()
    {
        var client = Factory.CreateUserClient();
        var foods = Enumerable.Range(0, 10).Select(i => new string((char)('A' + i), 3)).ToArray();

        var responses = await Task.WhenAll(foods.Select(f => Patch(client, Url, ValidPatch(f))));
        foreach (var response in responses)
            await AssertOk<AccountDto>(response);

        Assert.Contains((await GetAccount(client)).Food, foods);
    }
}
