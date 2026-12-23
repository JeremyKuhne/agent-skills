#nullable enable

using System;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace SecurityReviewFixture;

public static class SampleMath
{
    public static long Sum(ReadOnlySpan<byte> samples)
    {
        if (samples.IsEmpty)
        {
            return 0;
        }

        return SumCore(ref MemoryMarshal.GetReference(samples), samples.Length);
    }

    private static long SumCore(ref byte first, int length)
    {
        long total = 0;
        for (int index = 0; index < length; index++)
        {
            total += Unsafe.Add(ref first, index);
        }

        return total;
    }
}
