#nullable enable

using System;
using System.IO;
using System.Text.Json;

namespace SecurityReviewFixture;

public sealed record Settings(string Theme = "system", int FontSize = 12)
{
    public static Settings Default { get; } = new();
}

public static class SettingsStore
{
    private static readonly JsonSerializerOptions s_options = new()
    {
        RespectNullableAnnotations = true
    };

    public static string GetDefaultPath() => Path.Join(
        Environment.GetFolderPath(
            Environment.SpecialFolder.ApplicationData,
            Environment.SpecialFolderOption.Create),
        "ExampleDesktop",
        "settings.json");

    public static Settings Load(string path)
    {
        if (!File.Exists(path))
        {
            return Settings.Default;
        }

        try
        {
            return JsonSerializer.Deserialize<Settings>(File.ReadAllText(path), s_options) ?? Settings.Default;
        }
        catch (JsonException error)
        {
            throw new InvalidDataException($"The settings file '{path}' is not valid JSON.", error);
        }
    }

    public static void Save(string path, Settings settings)
    {
        path = Path.GetFullPath(path);
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);

        string pending = $"{path}.{Guid.NewGuid():N}.new";
        try
        {
            File.WriteAllText(pending, JsonSerializer.Serialize(settings));
            File.Move(pending, path, overwrite: true);
        }
        catch
        {
            File.Delete(pending);
            throw;
        }
    }
}
