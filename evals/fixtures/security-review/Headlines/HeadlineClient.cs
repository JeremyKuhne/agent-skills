#nullable enable

using System;
using System.Collections.Generic;
using System.Net.Http;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;

namespace SecurityReviewFixture;

public sealed class HeadlineClient
{
    public const string PlainTitlePattern = @"^(\w+\s?)*$";

    private static readonly Regex s_plainTitle = new(PlainTitlePattern);

    private readonly HttpClient _client = new()
    {
        BaseAddress = new Uri("https://headlines.example/"),
        MaxResponseContentBufferSize = 1024 * 1024,
        Timeout = TimeSpan.FromSeconds(15)
    };

    public async Task<IReadOnlyList<string>> GetTitlesAsync(CancellationToken cancellationToken)
    {
        string json = await _client.GetStringAsync("recent.json", cancellationToken);
        string?[] received = JsonSerializer.Deserialize<string?[]>(json) ?? [];

        List<string> titles = [];
        foreach (string? title in received)
        {
            if (title is not null && IsPlainTitle(title))
            {
                titles.Add(title);
            }
        }

        return titles;
    }

    public static bool IsPlainTitle(string title) => s_plainTitle.IsMatch(title);
}
