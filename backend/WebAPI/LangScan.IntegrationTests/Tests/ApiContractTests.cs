using LangScan.Domain.Exceptions.Reasons;
using LangScan.IntegrationTests.Infrastructure;
using System.Collections.Generic;
using System.Linq;
using System.Text.Json;
using System.Threading.Tasks;
using Xunit;

namespace LangScan.IntegrationTests.Tests;

/// <summary>
/// The OpenAPI document must describe exactly the responses the endpoints produce.
/// (Undeclared errors at runtime are caught separately: in Testing they turn into 500.)
/// </summary>
public class ApiContractTests(LangScanFactory factory) : ApiTest(factory)
{
    private const string ProblemRef = "#/components/schemas/ProblemDto";

    public static TheoryData<string, string, int[]> ExpectedResponses => new()
    {
        { "get", "/api/health", [204] },
        { "get", "/api/languages", [200] },
        { "get", "/api/account", [200, 401] },
        { "patch", "/api/account/animal", [200, 400, 401] },
        { "get", "/api/phrase-hierarchies", [200, 401] },
        { "post", "/api/phrase-hierarchies", [200, 400, 401, 404, 409] },
        { "get", "/api/phrase-hierarchies/{id}", [200, 400, 401, 404] },
        { "delete", "/api/phrase-hierarchies/{id}", [204, 400, 401] },
        { "patch", "/api/phrase-hierarchies/phrase-groups/{id}", [200, 400, 401, 404] },
        { "patch", "/api/phrase-hierarchies/phrases/{id}", [200, 400, 401, 404] },
        { "post", "/api/phrase-hierarchies/phrases", [200, 400, 401, 404, 409] },
        { "delete", "/api/phrase-hierarchies/phrases/{id}", [204, 400, 401] },
        { "post", "/api/phrase-hierarchies/generate", [200, 400, 401, 404, 409, 503] },
    };

    private async Task<JsonElement> GetPaths()
    {
        var response = await Factory.CreateAnonymousClient().GetAsync("swagger/v1/swagger.json");
        await AssertStatus(response, System.Net.HttpStatusCode.OK);

        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("paths").Clone();
    }

    [Theory]
    [MemberData(nameof(ExpectedResponses))]
    public async Task Endpoint_documents_exactly_the_expected_status_codes(string method, string path, int[] expected)
    {
        var responses = (await GetPaths()).GetProperty(path).GetProperty(method).GetProperty("responses");

        Assert.Equal(expected, responses.EnumerateObject().Select(r => int.Parse(r.Name)).Order());
    }

    [Fact]
    public async Task Every_endpoint_is_covered_by_this_test()
    {
        var documented = (await GetPaths()).EnumerateObject()
            .SelectMany(p => p.Value.EnumerateObject().Select(m => (m.Name, p.Name)))
            .ToHashSet();

        var expected = ExpectedResponses.Select(row => ((string)row.Data.Item1, (string)row.Data.Item2)).ToHashSet();

        Assert.Equal(expected.Order(), documented.Order());
    }

    [Fact]
    public async Task Every_error_response_is_a_problem_with_description()
    {
        var errors = new List<(string Where, JsonElement Response)>();

        foreach (var path in (await GetPaths()).EnumerateObject())
            foreach (var method in path.Value.EnumerateObject())
                foreach (var response in method.Value.GetProperty("responses").EnumerateObject().Where(r => r.Name[0] is '4' or '5'))
                    errors.Add(($"{method.Name} {path.Name} {response.Name}", response.Value));

        Assert.NotEmpty(errors);
        Assert.All(errors, e =>
        {
            string? schemaRef = e.Response.GetProperty("content").GetProperty("application/json")
                .GetProperty("schema").GetProperty("$ref").GetString();

            Assert.True(schemaRef == ProblemRef, $"{e.Where}: schema is {schemaRef}");
            Assert.False(string.IsNullOrWhiteSpace(e.Response.GetProperty("description").GetString()), $"{e.Where}: no description");
        });
    }

    [Fact]
    public async Task Error_descriptions_come_from_the_exceptions()
    {
        var responses = (await GetPaths()).GetProperty("/api/phrase-hierarchies/generate").GetProperty("post").GetProperty("responses");

        Assert.Equal(new AiUnavailable().Detail, responses.GetProperty("503").GetProperty("description").GetString());
        Assert.Equal(new AuthorizationRequired().Detail, responses.GetProperty("401").GetProperty("description").GetString());
    }

    [Fact]
    public async Task Errors_sharing_a_status_code_are_joined_into_one_description()
    {
        var responses = (await GetPaths()).GetProperty("/api/phrase-hierarchies").GetProperty("post").GetProperty("responses");

        Assert.Equal($"{new InvalidUserReference().Detail} | {new InvalidRequest().Detail}",
            responses.GetProperty("400").GetProperty("description").GetString());
    }

    [Fact]
    public async Task Success_responses_are_json_only_and_described()
    {
        var successes = new List<(string Where, JsonElement Response)>();

        foreach (var path in (await GetPaths()).EnumerateObject())
            foreach (var method in path.Value.EnumerateObject())
                foreach (var response in method.Value.GetProperty("responses").EnumerateObject().Where(r => r.Name[0] is '2'))
                    successes.Add(($"{method.Name} {path.Name} {response.Name}", response.Value));

        Assert.NotEmpty(successes);
        Assert.All(successes, s =>
        {
            Assert.False(string.IsNullOrWhiteSpace(s.Response.GetProperty("description").GetString()), $"{s.Where}: no description");

            if (s.Response.TryGetProperty("content", out var content))
                Assert.Equal(["application/json"], content.EnumerateObject().Select(c => c.Name));
        });
    }
}
