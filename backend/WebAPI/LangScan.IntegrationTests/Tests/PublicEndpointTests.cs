using LangScan.IntegrationTests.Infrastructure;
using LangScan.Infrastructure.Socket.Controllers.Languages.Dto;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Threading.Tasks;
using Xunit;

namespace LangScan.IntegrationTests.Tests;

public class PublicEndpointTests(LangScanFactory factory) : ApiTest(factory)
{
    [Fact]
    public async Task Health_returns_204_without_body()
    {
        var response = await Factory.CreateAnonymousClient().GetAsync("api/health");

        await AssertStatus(response, HttpStatusCode.NoContent);
        Assert.Empty(await response.Content.ReadAsByteArrayAsync());
    }

    [Fact]
    public async Task Languages_are_public_and_contain_the_seeded_set()
    {
        var languages = await AssertOk<List<LanguageDto>>(
            await Factory.CreateAnonymousClient().GetAsync("api/languages"));

        Assert.Equal(
            [(1L, "pl", "polish"), (2L, "en", "english"), (3L, "es", "spanish"), (4L, "de", "german"), (5L, "fr", "french"), (6L, "it", "italian")],
            languages.OrderBy(l => l.Id).Select(l => (l.Id, l.Code, l.EnglishName)));
    }

    [Fact]
    public async Task Languages_are_the_same_for_authenticated_users()
    {
        var anonymous = await AssertOk<List<LanguageDto>>(await Factory.CreateAnonymousClient().GetAsync("api/languages"));
        var authenticated = await AssertOk<List<LanguageDto>>(await Factory.CreateUserClient().GetAsync("api/languages"));

        Assert.Equal(anonymous.OrderBy(l => l.Id), authenticated.OrderBy(l => l.Id));
    }
}
