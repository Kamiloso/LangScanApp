using Microsoft.Extensions.Hosting;

namespace LangScan.Configuration;

public static class EnvironmentExtensions
{
    public const string Testing = "Testing";

    public static bool IsTesting(this IHostEnvironment environment)
        => environment.IsEnvironment(Testing);
}
