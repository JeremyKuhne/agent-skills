#nullable enable

using System;

namespace SecurityReviewFixture;

/// <summary>
///  Parses outlines such as <c>[[][]]</c>, where each bracket pair is one item.
/// </summary>
public static class OutlineParser
{
    /// <summary>
    ///  Returns the number of items in <paramref name="text"/>.
    /// </summary>
    /// <exception cref="FormatException">The brackets in <paramref name="text"/> do not match.</exception>
    public static int Parse(string text)
    {
        ArgumentNullException.ThrowIfNull(text);

        int position = 0;
        int count = 0;
        while (position < text.Length)
        {
            count += ParseItem(text, ref position);
        }

        return count;
    }

    private static int ParseItem(string text, ref int position)
    {
        if (text[position] != '[')
        {
            throw new FormatException($"Expected '[' at position {position}.");
        }

        position++;
        int count = 1;
        while (position < text.Length && text[position] != ']')
        {
            count += ParseItem(text, ref position);
        }

        if (position == text.Length)
        {
            throw new FormatException("The outline ends inside an item.");
        }

        position++;
        return count;
    }
}
