using System;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Text;

public static class StringProcessor
{
    /// <summary>
    /// Convert a string to a URL-friendly slug, equivalent to ActiveSupport's
    /// String#parameterize. Accepts a UTF-8 string pointer, returns a new
    /// UTF-8 string pointer that the caller must free with free_string.
    /// </summary>
    [UnmanagedCallersOnly(EntryPoint = "parameterize")]
    public static IntPtr Parameterize(IntPtr inputPtr)
    {
        string input = Marshal.PtrToStringUTF8(inputPtr) ?? string.Empty;
        string result = ParameterizeCore(input);
        return Marshal.StringToCoTaskMemUTF8(result);
    }

    /// <summary>
    /// Batch variant — takes an array of UTF-8 string pointers and a count,
    /// returns all slugs as a single newline-delimited UTF-8 string pointer.
    /// One FFI call for N strings instead of N calls.
    /// </summary>
    [UnmanagedCallersOnly(EntryPoint = "parameterize_batch")]
    public static IntPtr ParameterizeBatch(IntPtr strArray, int count)
    {
        var results = new string[count];
        for (int i = 0; i < count; i++)
        {
            IntPtr strPtr = Marshal.ReadIntPtr(strArray, i * IntPtr.Size);
            results[i] = ParameterizeCore(Marshal.PtrToStringUTF8(strPtr) ?? string.Empty);
        }
        return Marshal.StringToCoTaskMemUTF8(string.Join("\n", results));
    }

    /// <summary>
    /// Free memory allocated by parameterize or parameterize_batch.
    /// Every returned pointer must be freed exactly once.
    /// </summary>
    [UnmanagedCallersOnly(EntryPoint = "free_string")]
    public static void FreeString(IntPtr ptr)
    {
        Marshal.FreeCoTaskMem(ptr);
    }

    // The core algorithm. Five steps, all using .NET standard library methods:
    //
    //   1. Normalize to FormD — decomposes "é" into "e" + combining acute accent
    //   2. Skip combining marks — removes the accents, leaving base characters
    //   3. Keep ASCII alphanumerics — char.IsAsciiLetterOrDigit()
    //   4. Replace everything else with a separator, squeezing consecutive ones
    //   5. Downcase — char.ToLowerInvariant()
    //
    // No regex, no lookup tables, no NuGet packages.
    private static string ParameterizeCore(string input, char separator = '-')
    {
        string decomposed = input.Normalize(NormalizationForm.FormD);

        var sb = new StringBuilder(decomposed.Length);
        bool lastWasSeparator = true;

        foreach (char c in decomposed)
        {
            if (CharUnicodeInfo.GetUnicodeCategory(c) == UnicodeCategory.NonSpacingMark)
                continue;

            if (char.IsAsciiLetterOrDigit(c))
            {
                sb.Append(char.ToLowerInvariant(c));
                lastWasSeparator = false;
            }
            else if (!lastWasSeparator)
            {
                sb.Append(separator);
                lastWasSeparator = true;
            }
        }

        if (sb.Length > 0 && sb[sb.Length - 1] == separator)
            sb.Length--;

        return sb.ToString();
    }
}
