---
layout: post
title: "Advent of Code 2026, Day 1: counting IDs with three C# strategies"
redirect_from:
  - /2026/12/03/advent-of-code-2026-day-01.html
---

## Problem and approaches

[Day 1, Dusty Shed](https://adventofcode.com/2026/day/1) is a frequency
problem: Part 1 multiplies the three most-common container IDs; Part 2
multiplies the three least-common IDs **that actually occur**.

| Approach | Data structures and selection | Cost (`n` records, `u` distinct IDs, `r` ID range) |
| --- | --- | --- |
| Sorted baseline | Dictionary of ID to frequency/first-seen position; LINQ ordering and take-three | Conservative ordering bound `O(n + u log u)` time, `O(u)` space |
| Dictionary/top-three | The same dictionary, followed by three candidate slots | Expected `O(n + u)` time, `O(u)` space |
| Adaptive histogram | Offset-indexed count/order spans, followed by three candidate slots | Dense path `O(n + r)` time, `O(r)` space; bounded dictionary fallback |

## Humanslop

**Estimated approach score: 9/10** (best AI approach: 10/10).
The [upstream solution](https://github.com/Ungerfall/adventofcode/blob/cf776e85f8a6b0c89154451b466cac2cd39c3cb7/2026/day1.cs)
uses hash counting, which suits sparse IDs without assuming a maximum ID.
Its frequency-ordering query is more general than retaining just three
candidates. Explicit top/bottom-three retention specializes that selection;
LINQ can already partially select, so the deduction is small. This is an
approach estimate, not a timing score.

## AI Solution

The [C# 14 implementation](https://github.com/ungerfall-coauthored/adventofcode/blob/4fea15b1a351dcd25c62765a10b3d8d2ec1999b3/2026/coauthored/Day01/Solver/FrequencySolver.cs)
counts IDs in a dictionary, scans distinct entries while retaining three
candidates, then multiplies their IDs. Ties use first appearance; products
use checked `Int64` arithmetic.

<details markdown="1">
<summary>Show best-AI C#</summary>

Extracted from the benchmarked solver, omitting unrelated variants. Compile
with .NET 10 / C# 14 and checked arithmetic. Call `DictionaryTopThree(input,
leastCommon: false)` for Part 1; use `true` for Part 2.

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Runtime.InteropServices;

namespace Day01;

public static class FrequencySolver
{
    public static long DictionaryTopThree(string input, bool leastCommon)
    {
        Dictionary<int, Frequency> counts = Count(input);
        TopThree top = new(leastCommon);
        foreach (var pair in counts)
        {
            top.Add(new Candidate(pair.Key, pair.Value.Count, pair.Value.Order));
        }

        return top.Product;
    }

    private static Dictionary<int, Frequency> Count(string input)
    {
        Dictionary<int, Frequency> counts = [];
        foreach (ReadOnlySpan<char> line in input.AsSpan().Trim().EnumerateLines())
        {
            int id = ParseId(line);
            ref Frequency frequency = ref CollectionsMarshal.GetValueRefOrAddDefault(counts, id, out bool exists);
            if (!exists)
            {
                frequency.Order = counts.Count - 1;
            }

            frequency.Count++;
        }

        RequireThree(counts.Count);
        return counts;
    }

    private static int ParseId(ReadOnlySpan<char> line)
    {
        if (!int.TryParse(line.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out int id))
        {
            throw new FormatException("Each nonempty input line must contain one nonnegative Int32 ID.");
        }

        return id;
    }

    private static void RequireThree(int distinct)
    {
        if (distinct < 3)
        {
            throw new FormatException("At least three distinct IDs are required.");
        }
    }

    private struct Frequency
    {
        public int Count;
        public int Order;
    }

    private readonly record struct Candidate(int Id, int Count, int Order);

    private struct TopThree(bool leastCommon)
    {
        private Candidate first;
        private Candidate second;
        private Candidate third;
        private int size;

        public readonly long Product => checked((long)first.Id * second.Id * third.Id);

        public void Add(Candidate value)
        {
            if (size == 0 || Better(value, first))
            {
                third = second;
                second = first;
                first = value;
            }
            else if (size == 1 || Better(value, second))
            {
                third = second;
                second = value;
            }
            else if (size == 2 || Better(value, third))
            {
                third = value;
            }

            size = Math.Min(3, size + 1);
        }

        private readonly bool Better(Candidate value, Candidate other) =>
            value.Count == other.Count
                ? value.Order < other.Order
                : leastCommon ? value.Count < other.Count : value.Count > other.Count;
    }
}
```

</details>

| AI approach | Part 1 mean | Part 2 mean | Allocated per part |
| --- | ---: | ---: | ---: |
| Sorted | 48.52 us | 55.28 us | 53,808 B |
| Dictionary/top-three | 38.33 us | 32.53 us | 41,328 B |
| Adaptive histogram | 62.33 us | 46.30 us | 0 B on this stack path |

Dictionary/top-three had the lowest AI means; the histogram avoided managed
allocation but took longer. BenchmarkDotNet 0.15.8 on .NET 10 measured
parsing and solving, excluding I/O. Shared WSL2 noise limits timing precision.
[Full statistics, environment, and reproduction commands](https://github.com/ungerfall-coauthored/adventofcode/blob/4fea15b1a351dcd25c62765a10b3d8d2ec1999b3/2026/coauthored/Day01/BENCHMARKS.md).
