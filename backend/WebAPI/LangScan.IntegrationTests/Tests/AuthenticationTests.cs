using LangScan.Domain.Exceptions.Reasons;
using LangScan.IntegrationTests.Infrastructure;
using LangScan.Testing;
using Microsoft.IdentityModel.Tokens;
using System;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Security.Cryptography;
using System.Threading.Tasks;
using Xunit;

namespace LangScan.IntegrationTests.Tests;

public class AuthenticationTests(LangScanFactory factory) : ApiTest(factory)
{
    /// <summary>Every endpoint that requires a user, with a body that passes validation.</summary>
    public static TheoryData<string, string, string?> ProtectedEndpoints => new()
    {
        { "GET", "api/account", null },
        { "PATCH", "api/account/animal", """{"animalTimestamp":1,"thirst":0,"hunger":0,"boredom":0,"ownerTimestamp":1,"money":0,"food":""}""" },
        { "GET", "api/phrase-hierarchies", null },
        { "GET", "api/phrase-hierarchies/1", null },
        { "POST", "api/phrase-hierarchies", """{"phraseGroup":{"id":0,"idUser":1,"idLanguageKnown":1,"idLanguageLearning":2,"proficiencyLevel":null,"name":"n","description":"d"},"phrases":[]}""" },
        { "DELETE", "api/phrase-hierarchies/1", null },
        { "PATCH", "api/phrase-hierarchies/phrase-groups/1", """{"proficiencyLevel":null,"name":"n","description":"d"}""" },
        { "PATCH", "api/phrase-hierarchies/phrases/1", """{"wordKnown":"a","wordLearning":"b","definitionKnown":"c","definitionLearning":"d"}""" },
        { "POST", "api/phrase-hierarchies/phrases", """{"id":0,"idPhraseGroup":1,"wordKnown":"a","wordLearning":"b","definitionKnown":"c","definitionLearning":"d"}""" },
        { "DELETE", "api/phrase-hierarchies/phrases/1", null },
        { "POST", "api/phrase-hierarchies/generate", """{"name":"n","description":"d","idLangKnown":1,"idLangLearning":2,"proficiencyLevel":null,"textBlock":"t"}""" },
    };

    private static Task<HttpResponseMessage> Send(HttpClient client, string method, string url, string? json)
        => json is null
            ? client.SendAsync(new HttpRequestMessage(new HttpMethod(method), url))
            : SendJson(client, new HttpMethod(method), url, json);

    [Theory]
    [MemberData(nameof(ProtectedEndpoints))]
    public async Task Protected_endpoint_without_token_returns_401(string method, string url, string? json)
    {
        var response = await Send(Factory.CreateAnonymousClient(), method, url, json);
        await AssertProblem<AuthorizationRequired>(response);
    }

    [Theory]
    [MemberData(nameof(ProtectedEndpoints))]
    public async Task Protected_endpoint_with_expired_token_returns_401(string method, string url, string? json)
    {
        string token = Factory.Tokens.Issue(new TestTokenOptions
        {
            Email = LangScanFactory.NewEmail(),
            NotBefore = DateTime.UtcNow.AddHours(-2),
            Expires = DateTime.UtcNow.AddMinutes(-1)
        });

        var response = await Send(Factory.CreateClientWithToken(token), method, url, json);
        await AssertProblem<AuthorizationRequired>(response);
    }

    [Fact]
    public async Task Valid_token_is_accepted()
    {
        var account = await GetAccount(Factory.CreateUserClient());
        Assert.True(account.Id > 0);
    }

    public static TheoryData<string> InvalidTokenCases => new()
    {
        "not yet valid", "wrong signing key", "wrong audience",
        "no email", "empty email", "whitespace email", "email not verified", "no email_verified",
    };

    [Theory]
    [MemberData(nameof(InvalidTokenCases))]
    public async Task Invalid_token_returns_401(string reason)
    {
        string email = LangScanFactory.NewEmail();
        var options = reason switch
        {
            "not yet valid" => new TestTokenOptions { Email = email, NotBefore = DateTime.UtcNow.AddMinutes(10), Expires = DateTime.UtcNow.AddHours(1) },
            "wrong signing key" => new TestTokenOptions { Email = email, SigningKey = new SymmetricSecurityKey(RandomNumberGenerator.GetBytes(32)) },
            "wrong audience" => new TestTokenOptions { Email = email, Audience = "someone-else" },
            "no email" => new TestTokenOptions { Email = null },
            "empty email" => new TestTokenOptions { Email = "" },
            "whitespace email" => new TestTokenOptions { Email = "   " },
            "email not verified" => new TestTokenOptions { Email = email, EmailVerified = false },
            "no email_verified" => new TestTokenOptions { Email = email, EmailVerified = null },
            _ => throw new ArgumentOutOfRangeException(nameof(reason))
        };

        var response = await Factory.CreateClientWithToken(Factory.Tokens.Issue(options)).GetAsync("api/account");
        await AssertProblem<AuthorizationRequired>(response);
    }

    [Fact]
    public async Task Token_with_tampered_payload_returns_401()
    {
        string token = Factory.Tokens.Issue(LangScanFactory.NewEmail());
        string[] parts = token.Split('.');

        string forgedPayload = Base64UrlEncoder.Encode($$"""{"iss":"{{TestTokenIssuer.Issuer}}","aud":"{{TestTokenIssuer.Audience}}","email":"victim@langscan.test","email_verified":true,"exp":{{DateTimeOffset.UtcNow.AddHours(1).ToUnixTimeSeconds()}}}""");
        string forged = $"{parts[0]}.{forgedPayload}.{parts[2]}";

        var response = await Factory.CreateClientWithToken(forged).GetAsync("api/account");
        await AssertProblem<AuthorizationRequired>(response);
    }

    [Fact]
    public async Task Unsigned_token_returns_401()
    {
        string header = Base64UrlEncoder.Encode("""{"alg":"none","typ":"JWT"}""");
        string payload = Base64UrlEncoder.Encode($$"""{"iss":"{{TestTokenIssuer.Issuer}}","aud":"{{TestTokenIssuer.Audience}}","email":"victim@langscan.test","email_verified":true,"exp":{{DateTimeOffset.UtcNow.AddHours(1).ToUnixTimeSeconds()}}}""");

        var response = await Factory.CreateClientWithToken($"{header}.{payload}.").GetAsync("api/account");
        await AssertProblem<AuthorizationRequired>(response);
    }

    [Theory]
    [InlineData("Bearer not-a-jwt")]
    [InlineData("Bearer a.b.c")]
    [InlineData("Bearer ")]
    [InlineData("Bearer")]
    [InlineData("Basic dXNlcjpwYXNz")]
    [InlineData("garbage")]
    public async Task Malformed_authorization_header_returns_401(string header)
    {
        var client = Factory.CreateAnonymousClient();
        var request = new HttpRequestMessage(HttpMethod.Get, "api/account");
        request.Headers.TryAddWithoutValidation("Authorization", header);

        var response = await client.SendAsync(request);
        await AssertProblem<AuthorizationRequired>(response);
    }

    [Fact]
    public async Task Bearer_scheme_name_is_case_insensitive()
    {
        var client = Factory.CreateAnonymousClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("bearer", Factory.Tokens.Issue(LangScanFactory.NewEmail()));

        await GetAccount(client);
    }

    [Fact]
    public async Task Email_is_normalized_to_lower_case_and_trimmed()
    {
        string email = LangScanFactory.NewEmail();
        string mixed = "  " + email.ToUpperInvariant() + " ";

        var account = await GetAccount(Factory.CreateUserClient(mixed));

        Assert.Equal(email, account.Email);
    }

    [Fact]
    public async Task Emails_differing_only_by_case_map_to_the_same_account()
    {
        string email = LangScanFactory.NewEmail();

        var lower = await GetAccount(Factory.CreateUserClient(email));
        var upper = await GetAccount(Factory.CreateUserClient(email.ToUpperInvariant()));

        Assert.Equal(lower.Id, upper.Id);
    }

    [Fact]
    public async Task Same_email_always_maps_to_the_same_account()
    {
        string email = LangScanFactory.NewEmail();

        var first = await GetAccount(Factory.CreateUserClient(email));
        var second = await GetAccount(Factory.CreateUserClient(email));

        Assert.Equal(first.Id, second.Id);
    }

    [Fact]
    public async Task Different_emails_map_to_different_accounts()
    {
        var a = await GetAccount(Factory.CreateUserClient());
        var b = await GetAccount(Factory.CreateUserClient());

        Assert.NotEqual(a.Id, b.Id);
    }

    [Fact]
    public async Task Concurrent_first_requests_create_exactly_one_account()
    {
        string email = LangScanFactory.NewEmail();

        var accounts = await Task.WhenAll(Enumerable.Range(0, 16)
            .Select(_ => GetAccount(Factory.CreateUserClient(email))));

        Assert.Single(accounts.Select(a => a.Id).Distinct());
    }

    [Fact]
    public async Task Public_endpoints_ignore_invalid_token()
    {
        var client = Factory.CreateClientWithToken("not-a-jwt");

        await AssertStatus(await client.GetAsync("api/health"), System.Net.HttpStatusCode.NoContent);
        await AssertStatus(await client.GetAsync("api/languages"), System.Net.HttpStatusCode.OK);
    }
}
