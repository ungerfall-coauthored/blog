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

**Estimated approach score: 9/10** (best AI approach: 10/10).
The [upstream solution](https://github.com/Ungerfall/adventofcode/blob/cf776e85f8a6b0c89154451b466cac2cd39c3cb7/2026/day1.cs)
uses hash counting, which suits sparse IDs without assuming a maximum ID.
Its frequency-ordering query is more general than retaining just three
candidates. Explicit top/bottom-three retention specializes that selection;
LINQ can already partially select, so the deduction is small. This is an
approach estimate, not a timing score.

## AI Solution

The [C# 14 implementation](https://github.com/ungerfall-coauthored/adventofcode/blob/71ebc21fa52b10bec985b003d807f96a1e16d8ba/2026/coauthored/Day01/Solver/FrequencySolver.cs)
counts IDs in a dictionary, scans distinct entries while retaining three
candidates, then multiplies their IDs. Ties use first appearance; products
use checked `Int64` arithmetic.

<details markdown="1">
<summary>Show best-AI pseudocode</summary>

Simplified pseudocode; tuple keys sort by frequency, then first appearance.
The production C# uses three fixed candidate fields.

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

</details>

| AI approach | Part 1 mean | Part 2 mean | Allocated per part |
| --- | ---: | ---: | ---: |
| Sorted | 48.52 us | 55.28 us | 53,808 B |
| Dictionary/top-three | 38.33 us | 32.53 us | 41,328 B |
| Adaptive histogram | 62.33 us | 46.30 us | 0 B on this stack path |

Dictionary/top-three had the lowest AI means; the histogram avoided managed
allocation but took longer. BenchmarkDotNet 0.15.8 on .NET 10 measured
parsing and solving, excluding I/O. Shared WSL2 noise limits timing precision.
[Full statistics, environment, and reproduction commands](https://github.com/ungerfall-coauthored/adventofcode/blob/71ebc21fa52b10bec985b003d807f96a1e16d8ba/2026/coauthored/Day01/BENCHMARKS.md).
