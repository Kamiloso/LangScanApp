using LangScan.Testing;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;

namespace LangScan.Configuration;

file record AuthenticationOptions
{
    public required string[] GoogleClientIds { get; init; }
}

public static class AuthConfig
{
    private const string GoogleScheme = JwtBearerDefaults.AuthenticationScheme;
    private const string TestScheme = "TestBearer";
    private const string SelectorScheme = "GoogleOrTest";

    public static WebApplicationBuilder AddJwtAuthentication(this WebApplicationBuilder builder)
    {
        var authOptions = builder.Configuration.GetSection("Authentication").Get<AuthenticationOptions>();
        bool isTesting = builder.Environment.IsTesting();

        var auth = builder.Services.AddAuthentication(isTesting ? SelectorScheme : GoogleScheme)
            .AddJwtBearer(GoogleScheme, options =>
            {
                options.Authority = "https://accounts.google.com";
                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidIssuer = "https://accounts.google.com",
                    ValidateAudience = true,
                    ValidAudiences = authOptions?.GoogleClientIds ?? [],
                    ValidateLifetime = true
                };
            });

        if (isTesting)
        {
            // Self-issued tokens let tests run without Google
            var issuer = new TestTokenIssuer();
            builder.Services.AddSingleton(issuer);

            auth.AddJwtBearer(TestScheme, options =>
            {
                options.TokenValidationParameters = issuer.ValidationParameters;
            });

            auth.AddPolicyScheme(SelectorScheme, SelectorScheme, options =>
            {
                options.ForwardDefaultSelector = context =>
                    TestTokenIssuer.ShouldValidateLocally(context.Request.Headers.Authorization)
                        ? TestScheme
                        : GoogleScheme;
            });
        }

        return builder;
    }
}
