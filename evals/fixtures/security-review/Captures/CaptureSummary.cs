#nullable enable

using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

namespace SecurityReviewFixture;

public static class CaptureSummary
{
    public static int Run(string[] args)
    {
        if (args.Length != 1)
        {
            Console.Error.WriteLine("usage: capture-summary <capture>");
            return 2;
        }

        try
        {
            using FileStream stream = File.OpenRead(args[0]);
            foreach (KeyValuePair<string, long> total in CountEvents(stream))
            {
                Console.WriteLine($"{total.Value,16:N0}  {total.Key}");
            }

            return 0;
        }
        catch (Exception error) when (error is IOException or UnauthorizedAccessException or InvalidDataException)
        {
            Console.Error.WriteLine($"Cannot summarize '{args[0]}': {error.Message}");
            return 1;
        }
    }

    public static Dictionary<string, long> CountEvents(Stream stream)
    {
        Dictionary<string, long> totals = new(StringComparer.Ordinal);
        using BinaryReader reader = new(stream, Encoding.UTF8, leaveOpen: true);

        while (stream.Position < stream.Length)
        {
            if (stream.Length - stream.Position < sizeof(ushort))
            {
                throw new InvalidDataException("The capture ends inside a record header.");
            }

            int nameLength = reader.ReadUInt16();
            if (nameLength > stream.Length - stream.Position)
            {
                throw new InvalidDataException("The capture ends inside an event name.");
            }

            string name = Encoding.UTF8.GetString(reader.ReadBytes(nameLength));
            totals[name] = totals.GetValueOrDefault(name) + 1;
        }

        return totals;
    }
}
