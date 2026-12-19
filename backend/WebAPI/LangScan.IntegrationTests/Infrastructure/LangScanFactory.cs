using LangScan.Application.Interfaces;
using LangScan.Configuration;
using LangScan.Testing;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using System;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Threading.Tasks;
using Testcontainers.PostgreSql;
using Xunit;

[assembly: AssemblyFixture(typeof(LangScan.IntegrationTests.Infrastructure.LangScanFactory))]

namespace LangScan.IntegrationTests.Infrastructure;

/// <summary>
/// One backend + one disposable PostgreSQL container for the whole test run.
/// Tests stay independent by using a fresh user (unique email) each.
/// </summary>
public sealed class LangScanFactory : WebApplicationFactory<Program>, IAsyncLifetime
{
    /// <summary>Kept small, so the limits can be reached in tests.</summary>
    public const int SafetyCountLimit = 5;

    private readonly PostgreSqlContainer _postgres = new PostgreSqlBuilder("postgres:16-alpine").Build();

    public TestTokenIssuer Tokens => Services.GetRequiredService<TestTokenIssuer>();

    public async ValueTask InitializeAsync()
    {
        await _postgres.StartAsync();

        // Starts the server: applies migrations
        _ = Server;
    }

    public override async ValueTask DisposeAsync()
    {
        await base.DisposeAsync();
        await _postgres.DisposeAsync();
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment(EnvironmentExtensions.Testing);
        builder.UseSetting("ConnectionStrings:DefaultConnection", _postgres.GetConnectionString());
        builder.UseSetting("AppConfig:SafetyCountLimit", SafetyCountLimit.ToString());

        builder.ConfigureTestServices(services =>
        {
            services.AddScoped<IAiBrain, FakeAiBrain>();
        });
    }

    public static string NewEmail() => $"user-{Guid.NewGuid():N}@langscan.test";

    public HttpClient CreateAnonymousClient() => CreateClient();

    public HttpClient CreateClientWithToken(string token)
    {
        var client = CreateClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        return client;
    }

    /// <summary>Client authenticated as a brand new user.</summary>
    public HttpClient CreateUserClient(string? email = null)
        => CreateClientWithToken(Tokens.Issue(email ?? NewEmail()));
}
