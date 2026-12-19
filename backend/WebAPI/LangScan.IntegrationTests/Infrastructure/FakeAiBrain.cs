using LangScan.Application.Interfaces;
using LangScan.Domain.Exceptions.Reasons;
using LangScan.Domain.Model.Ai;
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace LangScan.IntegrationTests.Infrastructure;

/// <summary>
/// Deterministic AI replacement. The behaviour is chosen by directives in the text block,
/// so parallel tests never interfere with each other:
/// <list type="bullet">
/// <item><c>[ai:unavailable]</c> - behaves like all providers failed</item>
/// <item><c>[ai:count:N]</c> - returns exactly N phrases</item>
/// <item>otherwise - one phrase per distinct word (directives excluded)</item>
/// </list>
/// Every request is recorded in <see cref="Requests"/>.
/// </summary>
public partial class FakeAiBrain : IAiBrain
{
    public static ConcurrentQueue<AiRequest> Requests { get; } = new();

    public static IEnumerable<AiRequest> RequestsContaining(string marker)
        => Requests.Where(r => r.TextBlock.Contains(marker, StringComparison.Ordinal));

    public Task<IEnumerable<AiResponse>> ProcessTextBlock(AiRequest request)
    {
        Requests.Enqueue(request);

        if (request.TextBlock.Contains("[ai:unavailable]", StringComparison.Ordinal))
            throw new AiUnavailable();

        var count = CountDirective().Match(request.TextBlock);
        if (count.Success)
        {
            int n = int.Parse(count.Groups[1].Value);
            return Task.FromResult(Enumerable.Range(1, n).Select(i => Translate($"word{i}")));
        }

        var words = Directive().Replace(request.TextBlock, " ")
            .Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries)
            .Distinct();

        return Task.FromResult(words.Select(Translate));
    }

    public static AiResponse Translate(string word) => new(
        WordKnown: $"known:{word}",
        WordLearning: word,
        DefinitionKnown: $"definition-known:{word}",
        DefinitionLearning: $"definition-learning:{word}");

    [GeneratedRegex(@"\[ai:count:(\d+)\]")]
    private static partial Regex CountDirective();

    [GeneratedRegex(@"\[ai:[^\]]*\]")]
    private static partial Regex Directive();
}
