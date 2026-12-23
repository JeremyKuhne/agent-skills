#nullable enable

using System;
using System.IO;

namespace SecurityReviewFixture;

public static class IndexedCapture
{
    public const int HeaderLength = 16;
    public const int RecordLength = 64;

    public static long GetRecordCount(Stream stream) =>
        Math.Max(0, stream.Length - HeaderLength) / RecordLength;

    public static byte[] ReadRecord(Stream stream, int index)
    {
        if (index < 0 || index >= GetRecordCount(stream))
        {
            throw new ArgumentOutOfRangeException(nameof(index));
        }

        stream.Position = HeaderLength + index * RecordLength;

        byte[] record = new byte[RecordLength];
        stream.ReadExactly(record);
        return record;
    }
}
