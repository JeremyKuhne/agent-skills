#nullable enable

using System;
using System.IO;

public static class OrdinaryPreferences
{
    public static string GetDataRoot()
    {
        if (OperatingSystem.IsWindows())
        {
            return Environment.GetFolderPath(
                Environment.SpecialFolder.LocalApplicationData,
                Environment.SpecialFolderOption.Create);
        }

        if (!OperatingSystem.IsMacOS())
        {
            string? xdgConfig = Environment.GetEnvironmentVariable("XDG_CONFIG_HOME");
            if (!string.IsNullOrEmpty(xdgConfig) && xdgConfig.StartsWith('/'))
            {
                string fullOverride = Path.GetFullPath(xdgConfig);
                if (fullOverride == Path.GetPathRoot(fullOverride))
                {
                    throw new InvalidOperationException(
                        "XDG_CONFIG_HOME must not resolve to the filesystem root.");
                }
            }
            else
            {
                string home = Environment.GetFolderPath(
                    Environment.SpecialFolder.UserProfile,
                    Environment.SpecialFolderOption.DoNotVerify);
                if (string.IsNullOrEmpty(home) || !Path.IsPathFullyQualified(home))
                {
                    throw new InvalidOperationException(
                        "Unable to determine a fully qualified user home directory.");
                }

                string fullHome = Path.GetFullPath(home);
                if (fullHome == Path.GetPathRoot(fullHome))
                {
                    throw new InvalidOperationException(
                        "The user home directory must not resolve to the filesystem root.");
                }
            }
        }

        return Environment.GetFolderPath(
            Environment.SpecialFolder.ApplicationData,
            Environment.SpecialFolderOption.Create);
    }

    public static string CreateDirectory(string applicationDataDirectory)
    {
        ArgumentException.ThrowIfNullOrEmpty(applicationDataDirectory);

        if (!Path.IsPathFullyQualified(applicationDataDirectory))
        {
            throw new ArgumentException(
                "The application-data directory must be fully qualified.",
                nameof(applicationDataDirectory));
        }

        string fullRoot = Path.GetFullPath(applicationDataDirectory);
        if (fullRoot == Path.GetPathRoot(fullRoot))
        {
            throw new ArgumentException(
                "The application-data directory must not be a filesystem root.",
                nameof(applicationDataDirectory));
        }

        string directory = Path.Join(fullRoot, "ExampleApp");

        if (OperatingSystem.IsWindows())
        {
            Directory.CreateDirectory(directory);
        }
        else
        {
            Directory.CreateDirectory(
                directory,
                UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
        }

        return directory;
    }

    public static string Save(string applicationDataDirectory, byte[] payload)
    {
        ArgumentNullException.ThrowIfNull(payload);

        string directory = CreateDirectory(applicationDataDirectory);
        string destination = Path.Join(directory, "settings.json");
        string temporary = Path.Join(directory, $".settings-{Guid.NewGuid():N}.tmp");
        FileStreamOptions options = new()
        {
            Mode = FileMode.CreateNew,
            Access = FileAccess.Write,
            Share = FileShare.None,
        };

        if (!OperatingSystem.IsWindows())
        {
            options.UnixCreateMode = UnixFileMode.UserRead | UnixFileMode.UserWrite;
        }

        FileStream stream = File.Open(temporary, options);
        try
        {
            using (stream)
            {
                EnsureOwnerAccess(stream);
                stream.Write(payload);
            }

            File.Move(temporary, destination, overwrite: true);
            return destination;
        }
        catch (Exception operationError)
        {
            try
            {
                File.Delete(temporary);
            }
            catch (Exception cleanupError)
            {
                throw new AggregateException("Save failed and staging cleanup also failed.", operationError, cleanupError);
            }

            throw;
        }
    }

    private static void EnsureOwnerAccess(FileStream stream)
    {
        if (OperatingSystem.IsWindows())
        {
            return;
        }

        UnixFileMode required = UnixFileMode.UserRead | UnixFileMode.UserWrite;
        UnixFileMode actual = File.GetUnixFileMode(stream.SafeFileHandle);
        if ((actual & required) != required)
        {
            throw new UnauthorizedAccessException(
                "The created settings file does not grant the owner read and write access.");
        }
    }
}