using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using System;
using System.Collections.Generic;
using System.Security.Cryptography;

namespace LangScan.Testing;

public record TestTokenOptions
{
    /// <summary>Null omits the claim.</summary>
    public string? Email { get; init; }

    /// <summary>Null omits the claim.</summary>
    public bool? EmailVerified { get; init; } = true;

    public string Issuer { get; init; } = TestTokenIssuer.Issuer;
    public string Audience { get; init; } = TestTokenIssuer.Audience;
    public DateTime NotBefore { get; init; } = DateTime.UtcNow.AddMinutes(-1);
    public DateTime Expires { get; init; } = DateTime.UtcNow.AddHours(1);

    /// <summary>Null signs with the issuer's own key.</summary>
    public SecurityKey? SigningKey { get; init; }
}

public sealed class TestTokenIssuer
{
    public const string Issuer = "https://langscan.test";
    public const string Audience = "langscan-integration-tests";

    // Random per process and never leaves memory
    private readonly SymmetricSecurityKey _key = new(RandomNumberGenerator.GetBytes(32));

    public TokenValidationParameters ValidationParameters => new()
    {
        ValidateIssuer = true,
        ValidIssuer = Issuer,
        ValidateAudience = true,
        ValidAudience = Audience,
        ValidateLifetime = true,
        ClockSkew = TimeSpan.Zero,
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = _key
    };

    public string Issue(string email) => Issue(new TestTokenOptions { Email = email });

    public string Issue(TestTokenOptions options)
    {
        var claims = new Dictionary<string, object>();

        if (options.Email is not null)
            claims["email"] = options.Email;

        if (options.EmailVerified is not null)
            claims["email_verified"] = options.EmailVerified.Value;

        var handler = new JsonWebTokenHandler { SetDefaultTimesOnTokenCreation = false };

        return handler.CreateToken(new SecurityTokenDescriptor
        {
            Issuer = options.Issuer,
            Audience = options.Audience,
            NotBefore = options.NotBefore,
            IssuedAt = options.NotBefore,
            Expires = options.Expires,
            Claims = claims,
            SigningCredentials = new SigningCredentials(
                options.SigningKey ?? _key, SecurityAlgorithms.HmacSha256)
        });
    }

    public static bool ShouldValidateLocally(string? authorizationHeader)
    {
        const string prefix = "Bearer ";

        if (authorizationHeader is null || !authorizationHeader.StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
            return false;

        string token = authorizationHeader[prefix.Length..].Trim();
        var handler = new JsonWebTokenHandler();

        // Non-JWT values fail either way; validating them locally avoids contacting Google
        if (!handler.CanReadToken(token))
            return true;

        try
        {
            return handler.ReadJsonWebToken(token).Issuer == Issuer;
        }
        catch (ArgumentException)
        {
            return true;
        }
    }
}
