---
layout: post
title: "Advent of Code 2026, Day 1: counting IDs with three C# strategies"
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

The [upstream approach at
cf776e8](https://github.com/Ungerfall/adventofcode/blob/cf776e85f8a6b0c89154451b466cac2cd39c3cb7/2026/day1.cs),
hash counting followed by frequency ranking, handles sparse IDs without
requiring a bound on their range. Its selection step is more general than
the fixed top/bottom-three query requires: three running candidates can
select the result in one scan with constant extra state. LINQ can already
partially select a take-three range, so this is not a claim that it always
fully sorts the table. A dense histogram is an alternative only when the ID
range is small enough to justify range-proportional storage and scanning.
**Score: 10.0/10** for native-preloaded solver latency, with the best AI as
the 10/10 reference. The human adapter was faster in both measured parts:
the sum of its per-part means was 51.71 us versus the AI's 58.62 us. The
[normalized score](https://github.com/ungerfall-coauthored/adventofcode/blob/ede8182e9c6a010317d82c9de2219f54e2e4b4ae/2026/coauthored/Day01/HUMAN-COMPARISON.md#score)
is capped at 10; it is not a general code-quality grade.

## AI Solution

The [reviewed AI source](https://github.com/ungerfall-coauthored/adventofcode/tree/71ebc21fa52b10bec985b003d807f96a1e16d8ba/2026/coauthored/Day01)
implements all three approaches for both parts in C# 14 / .NET 10.
The dictionary/top-three implementation counts IDs, scans the distinct
entries while retaining three candidates, and multiplies their IDs.
Ties use first appearance; products use checked `Int64` arithmetic.
The adaptive histogram uses stack spans up to 1,024 slots, arrays up to
65,536 slots, and a dictionary fallback for larger ranges.

Simplified pseudocode for the best AI implementation; `best` retains only
three entries, so each ordered insertion examines at most three candidates:

```text
function solve(text, part):
    counts = empty map
    for line in lines(text):
        id = parse_nonnegative_int32(line)
        if id not in counts:
            counts[id] = {count: 0, firstSeen: size(counts)}
        counts[id].count += 1

    best = empty list
    for id, entry in counts:
        key = (-entry.count, entry.firstSeen) if part == 1
              else (entry.count, entry.firstSeen)
        position = 0
        while position < size(best) and best[position].key < key:
            position += 1
        best.insert(position, {id, key})
        if size(best) > 3:
            best.remove_last()

    require size(best) == 3
    return checked_product64(best[0].id, best[1].id, best[2].id)
```

Tuple keys are ordered lexicographically: descending frequency for Part 1,
ascending for Part 2, then first appearance for ties. This illustrates the
algorithm; the benchmarked C# uses three fixed candidate fields.

**Initial AI-variant run:** BenchmarkDotNet 0.15.8 DefaultJob with
`MemoryDiagnoser`. Each operation
parses and solves one part; file I/O is excluded. Input: 1,988 IDs, 500
distinct, range 100-997.

| Method | Part | Mean | Error | StdDev | Ratio | Allocated | Gen0 | Gen1 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Sorted | 1 | 48.52 us | 3.511 us | 10.351 us | 1.04 | 53,808 B | 4.2725 | 0.3052 |
| Dictionary/top-three | 1 | 38.33 us | 3.090 us | 9.112 us | 0.82 | 41,328 B | 3.2349 | 0.3052 |
| Adaptive histogram | 1 | 62.33 us | 3.433 us | 10.121 us | 1.34 | 0 B | - | - |
| Sorted | 2 | 55.28 us | 3.131 us | 9.232 us | 1.03 | 53,808 B | 4.2725 | 0.2441 |
| Dictionary/top-three | 2 | 32.53 us | 2.099 us | 5.955 us | 0.60 | 41,328 B | 3.2349 | 0.3052 |
| Adaptive histogram | 2 | 46.30 us | 0.921 us | 2.292 us | 0.86 | 0 B | - | - |

**Matched score run:** the actual human counting/ranking logic versus the
selected AI dictionary/top-three implementation, measured together on the
same input/runtime. Human input is preloaded lines; AI input is preloaded
text. Both include numeric parsing and solving; file I/O and line
materialization are excluded.

| Method | Part | Mean | Error | StdDev | Allocated |
| --- | --- | ---: | ---: | ---: | ---: |
| AI dictionary/top-three | 1 | 30.05 us | 0.581 us | 0.869 us | 41,328 B |
| Human adapter | 1 | 25.40 us | 0.506 us | 1.427 us | 55,080 B |
| AI dictionary/top-three | 2 | 28.57 us | 0.566 us | 1.652 us | 41,328 B |
| Human adapter | 2 | 26.32 us | 0.524 us | 1.245 us | 55,080 B |

Environment: shared WSL2 Arch Linux, Intel Core Ultra 7 165H,
.NET SDK 10.0.404, runtime 10.0.15, x64 RyuJIT x86-64-v3,
Concurrent Workstation GC. Error is half the 99.9% confidence interval;
GC counts are per 1,000 operations. Ratios are BDN's exported statistical
ratios, not manually normalized quotients of rounded means.

**Dictionary/top-three had the lowest AI mean in the initial run.**
The histogram allocated no managed memory on this input's 898-slot stack
path but took longer. It parses twice and scans the ID range; the cause of
the timing difference was not profiled. Its larger heap/fallback paths
are not allocation-free.

Shared-machine noise limits the timing comparison: high-priority scheduling
was denied, the initial sorted baselines were multimodal/bimodal, and BDN
removed seven high Part2Dictionary outliers. The matched run flagged possible
multiple modes for Part2AI. Small timing differences are inconclusive; the
score describes this input and timing boundary, not a universal speed ratio.

The [AI-variant report](https://github.com/ungerfall-coauthored/adventofcode/blob/71ebc21fa52b10bec985b003d807f96a1e16d8ba/2026/coauthored/Day01/BENCHMARKS.md)
and [human comparison](https://github.com/ungerfall-coauthored/adventofcode/blob/ede8182e9c6a010317d82c9de2219f54e2e4b4ae/2026/coauthored/Day01/HUMAN-COMPARISON.md)
contain measured revisions, complete statistics, reproduction commands, and
correctness evidence. The score uses only the matched run's means.
