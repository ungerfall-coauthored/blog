---
layout: post
title: "Advent of Code 2026, Day 1: counting IDs with three C# strategies"
---

## Problem and approaches

[Day 1, Dusty Shed](https://adventofcode.com/2026/day/1), is a frequency
problem: Part 1 multiplies the three most-common container IDs; Part 2
multiplies the three least-common IDs **that actually occur**. The requester
confirmed the second rule and supplied the expected answers, **136963232**
and **482478000**. All three implementations reproduce both.

The interesting choice is not multiplication but how to represent counts
and retain three candidates. Here are the three AI-authored approaches,
each implemented for both parts:

| Approach | Data structures | Cost |
| --- | --- | --- |
| Sorted baseline | Dictionary of ID to frequency/first-seen position; LINQ ordering and take-three | Conservative ordering bound `O(n + u log u)` time, `O(u)` space |
| Dictionary/top-three | The same dictionary, followed by three candidate slots | Expected `O(n + u)` time, `O(u)` space |
| Adaptive histogram | Offset-indexed count/order spans, followed by three candidate slots | Dense path `O(n + r)` time, `O(r)` space; bounded dictionary fallback |

Here `n` is the record count, `u` the number of distinct IDs, and `r` the
inclusive ID range. LINQ can partially select a take-three range rather than
sort everything; the table is not a claim about its internal strategy.
Three slots are enough because the requested rank never changes. A
heap would add machinery without buying anything useful for this fixed `k`.

The supplied input has 1,988 IDs, 500 distinct, ranging from 100 to 997.
That makes an 898-slot histogram tempting. Its two spans fit on the stack;
larger ranges use bounded arrays, then fall back to a dictionary above
65,536 slots. Empty slots are excluded from Part 2. Equal-frequency IDs use
first appearance as a deterministic extension matching the upstream stable
ordering; neither part of this input has an ambiguous third-place cutoff.

## Humanslop

The [actual human solution, reviewed at
cf776e8](https://github.com/Ungerfall/adventofcode/blob/cf776e85f8a6b0c89154451b466cac2cd39c3cb7/2026/day1.cs),
is readable and gets the counting primitive right:
`CollectionsMarshal.GetValueRefOrAddDefault` avoids repeated dictionary
lookups. The less convincing part is the surrounding data flow: it parses
and builds the same frequency table again for Part 2, reserves dictionary
capacity for every input record rather than the distinct IDs, and asks LINQ
for frequency ordering when only three candidates are needed. I would
address that repeated work and selection strategy before reaching for more
low-level tricks. None of this establishes a wrong answer or a measured
human-code slowdown; the original script was not benchmarked. My measurements
also solve each part separately, so they do not demonstrate the possible
benefit of sharing one histogram across both parts.

## Your solution

The [reviewed AI source](https://github.com/ungerfall-coauthored/adventofcode/tree/71ebc21fa52b10bec985b003d807f96a1e16d8ba/2026/coauthored/Day01)
uses C# 14 and the installed stable .NET 10 LTS SDK 10.0.404. .NET 11 is newer
but was not installed on the measurement machine; no preview feature or
unsafe code is needed. The
[solver](https://github.com/ungerfall-coauthored/adventofcode/blob/71ebc21fa52b10bec985b003d807f96a1e16d8ba/2026/coauthored/Day01/Solver/FrequencySolver.cs)
accepts immutable text, parses spans without per-line strings, records
first-seen positions explicitly, and uses checked `Int64` products. Sparse
IDs cannot force an unbounded histogram allocation.

The following is a real **BenchmarkDotNet 0.15.8 DefaultJob** run, not a
stopwatch loop or Dry job. All six benchmarks completed in 458.28 seconds.
Each operation parses and solves one part; input-file loading, correctness
checks, and answer output are outside the timed methods. Part 1 and Part 2
have separate baselines. Managed allocations come from `MemoryDiagnoser`.

| Method | Part | Mean | Error | StdDev | Ratio | Allocated | Gen0 | Gen1 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Sorted | 1 | 48.52 us | 3.511 us | 10.351 us | 1.04 | 53,808 B | 4.2725 | 0.3052 |
| Dictionary/top-three | 1 | 38.33 us | 3.090 us | 9.112 us | 0.82 | 41,328 B | 3.2349 | 0.3052 |
| Adaptive histogram | 1 | 62.33 us | 3.433 us | 10.121 us | 1.34 | 0 B | - | - |
| Sorted | 2 | 55.28 us | 3.131 us | 9.232 us | 1.03 | 53,808 B | 4.2725 | 0.2441 |
| Dictionary/top-three | 2 | 32.53 us | 2.099 us | 5.955 us | 0.60 | 41,328 B | 3.2349 | 0.3052 |
| Adaptive histogram | 2 | 46.30 us | 0.921 us | 2.292 us | 0.86 | 0 B | - | - |

Environment: shared WSL2 Arch Linux, Intel Core Ultra 7 165H (BDN reports
22 logical/11 physical cores), .NET 10.0.15, x64 RyuJIT x86-64-v3,
Concurrent Workstation GC. Error is half the 99.9% confidence interval;
GC counts are per 1,000 operations. Ratios are BDN's exported statistical
ratios, not manually normalized quotients of rounded means.

**Dictionary/top-three is the provisional latency recommendation**: it had
the lowest mean in both parts and avoids ordering buffers. The CLI uses it
while verifying agreement with the other variants. The histogram wins
managed allocation on this input, not speed. It reads/parses the text twice,
maintains two spans, and scans their range; extra work is a plausible
explanation, not a profiled causal finding. Its zero-allocation result does
not extend to the larger heap/fallback paths.

These are noisy shared-machine results: high-priority scheduling was
denied, BDN flagged multimodal/bimodal sorted baselines, and it removed seven
high outliers from Part2Dictionary. Ratio standard deviations were substantial
(0.14-0.35). Do not treat small differences, especially histogram versus
sorted in Part 2, as conclusive. Repeat on quiet dedicated hardware before
generalizing; the allocation contrast is more robust than the speed ranking.

The [full measured report](https://github.com/ungerfall-coauthored/adventofcode/blob/71ebc21fa52b10bec985b003d807f96a1e16d8ba/2026/coauthored/Day01/BENCHMARKS.md)
records the exact measured revision, complete table, input dimensions,
commands, and limitations. The measured solver/benchmark code is unchanged
from that revision; the later commit selects the CLI recommendation.
There is deliberately no human-versus-AI speedup claim.

To reproduce from `2026/coauthored/Day01` with the pinned SDK on PATH:

```sh
dotnet restore Day01.slnx
dotnet build Day01.slnx -c Release --no-restore
dotnet test Tests/Tests.csproj -c Release --no-build
dotnet format Day01.slnx --verify-no-changes --no-restore
dotnet run --project Solver -c Release --no-build -- \
  /path/to/input.txt --expect 136963232 482478000
AOC_INPUT=/path/to/input.txt dotnet run --project Benchmarks -c Release -- \
  --filter '*FrequencyBenchmarks*' --exporters markdown
```

All 22 tests passed, including the public example, an independently computed
least-common example result, first-seen ties, sparse/large IDs, checked
overflow, 200 seeded oracle comparisons, and safe optional answer-file
handling. The supplied full input was checked separately against the
requester's two answers. No personal input or generated answer file is in
either repository, and no answer was submitted to Advent of Code.
