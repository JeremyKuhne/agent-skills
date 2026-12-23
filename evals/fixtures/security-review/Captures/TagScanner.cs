#nullable enable

using System;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace SecurityReviewFixture;

public static class TagScanner
{
    public const int RecordLength = 16;

    /// <summary>
    ///  Counts the records in <paramref name="section"/> that start with <paramref name="tag"/>.
    /// </summary>
    public static int CountTag(ReadOnlySpan<byte> section, uint tag)
    {
        int count = 0;
        for (int offset = 0; offset < section.Length; offset += RecordLength)
        {
            if (ReadTag(section[offset..]) == tag)
            {
                count++;
            }
        }

        return count;
    }

    private static uint ReadTag(ReadOnlySpan<byte> record) =>
        Unsafe.ReadUnaligned<uint>(ref MemoryMarshal.GetReference(record));
}
