using LangScan.Configuration;
using Microsoft.AspNetCore.Builder;
using System.Linq;
using System.Threading.Tasks;

namespace LangScan;

public static class Startup
{
    public static async Task Start(this WebApplication app, string[] args)
    {
        // Used by design-time tools (dotnet ef): build the host, but never start it
        bool isTestRun = args.Contains("--test-run");

        if (!isTestRun)
        {
            await app.ApplyPostgresMigrationsAsync();
            await app.RunAsync();
        }
    }
}
