---
layout: post
title: "Advent of Code 2026, Day 2: maximizing travel on a color ring"
redirect_from:
  - /2026/12/03/advent-of-code-2026-day-02.html
---

## Problem and approaches

The robot follows a six-color cycle. Part 1 executes the given instructions;
Part 2 rearranges the same instructions to maximize distance by choosing the
farthest available next color. See the [Day 2 puzzle
statement](https://adventofcode.com/2026/day/2).

| Approach | Representation and selection | Complexity (`n` instructions, `k = 6` colors) |
| --- | --- | --- |
| Part 1 direct | Input span; calculate each forward ring distance | `O(n)` time, `O(1)` space |
| Part 1 lookup | Input span and a 6-by-6 transition-distance table | `O(n)` time, `O(1)` space |
| Part 2 greedy scan | Six color counters; test each available color and select the greatest distance | `O(nk)` time (`O(n)` for fixed `k`), `O(k)` space (`O(1)`) |
| Part 2 cyclic mask | Six counters and a `k`-bit occupancy mask; scan backward from the current color to the farthest available one | `O(nk)` time (`O(n)` for fixed `k`), `O(k)` space (`O(1)`) |

## Humanslop

The [upstream implementation at the reviewed
commit](https://github.com/Ungerfall/adventofcode/blob/cf776e85f8a6b0c89154451b466cac2cd39c3cb7/2026/day2.cs)
sorts instruction characters by descending ring index, treating red as index
6, then walks that order. From the required red start, this fixed ordering is
equivalent to repeatedly choosing the farthest available next color, including
the wraparound, and repeated colors remain grouped. Comparison-sorting `n`
characters takes `O(n log n)` time and `O(n)` auxiliary space, whereas counting
the six colors and searching the cyclic predecessor takes `O(n)` time and
`O(1)` auxiliary space. The approach is correct and well suited to the rule;
the sort does more work than the fixed alphabet requires.
**Estimated approach score: 9/10**.

## AI Solution

The AI-authored Part 1 variants calculate forward distance directly or use a
precomputed transition table. For Part 2, the greedy scan ranks all available
colors by distance; the recommended cyclic-mask variant searches backward
from the current color, where the first occupied color is farthest. At each
position, distinct colors have distinct distances, so there is no cross-color
tie; duplicate instructions are tracked by counts.

| AI-authored variant | Mean | Error | StdDev | Ratio | Allocated |
| --- | ---: | ---: | ---: | ---: | ---: |
| Part 1 direct | 5.347 us | 0.0523 us | 0.0490 us | 1.00 | 0 B |
| Part 1 lookup | 5.095 us | 0.1009 us | 0.1347 us | 0.95 (+/- 0.03) | 0 B |
| Part 2 greedy scan | 11.852 us | 0.2361 us | 0.5182 us | 1.00 | 0 B |
| Part 2 cyclic mask | 8.127 us | 0.1056 us | 0.0936 us | 0.69 (+/- 0.03) | 0 B |

The lookup variant had a slightly lower measured Part 1 mean, while both
variants have the same asymptotic complexity; the cyclic-mask variant had the
lower measured Part 2 mean. These results are specific to the reported input
and environment. See the [reviewed AI solver
source](https://github.com/ungerfall-coauthored/adventofcode/blob/4fea15b1a351dcd25c62765a10b3d8d2ec1999b3/2026/coauthored/Day02/Solver/RobotSolver.cs)
and [full benchmark
report](https://github.com/ungerfall-coauthored/adventofcode/blob/4fea15b1a351dcd25c62765a10b3d8d2ec1999b3/2026/coauthored/Day02/BENCHMARKS.md)
for the environment and reproduction details.

<details markdown="1">
<summary>Show best-AI C# implementation</summary>

The following excerpt contains the direct Part 1 solver and both AI Part 2
selection variants from the frozen implementation. The cyclic-mask variant
was the measured Part 2 recommendation.

```csharp
using System;

namespace Day02;

public static class RobotSolver
{
    private const int ColorCount = 6;

    public static long Part1Direct(string input)
    {
        ReadOnlySpan<char> instructions = Validate(input);
        int position = 0;
        long distance = 0;

        foreach (char instruction in instructions)
        {
            int target = ColorIndex(instruction);
            distance = checked(distance + Distance(position, target));
            position = target;
        }

        return distance;
    }

    public static long Part2GreedyScan(string input)
    {
        ReadOnlySpan<char> instructions = Validate(input);
        int[] remaining = CountColors(instructions);
        int position = 0;
        long distance = 0;

        for (int step = 0; step < instructions.Length; step++)
        {
            int bestTarget = -1;
            int bestDistance = -1;
            for (int target = 0; target < ColorCount; target++)
            {
                if (remaining[target] == 0)
                {
                    continue;
                }

                int candidateDistance = Distance(position, target);
                if (candidateDistance > bestDistance)
                {
                    bestTarget = target;
                    bestDistance = candidateDistance;
                }
            }

            remaining[bestTarget]--;
            distance = checked(distance + bestDistance);
            position = bestTarget;
        }

        return distance;
    }

    public static long Part2CyclicMask(string input)
    {
        ReadOnlySpan<char> instructions = Validate(input);
        int[] remaining = CountColors(instructions);
        int occupied = 0;
        for (int color = 0; color < ColorCount; color++)
        {
            if (remaining[color] > 0)
            {
                occupied |= 1 << color;
            }
        }

        int position = 0;
        long distance = 0;
        for (int step = 0; step < instructions.Length; step++)
        {
            int target = -1;
            int movement = 0;
            for (int offset = 0; offset < ColorCount; offset++)
            {
                int candidate = (position - offset + ColorCount) % ColorCount;
                if ((occupied & (1 << candidate)) != 0)
                {
                    target = candidate;
                    movement = ColorCount - offset;
                    break;
                }
            }

            if (--remaining[target] == 0)
            {
                occupied &= ~(1 << target);
            }

            distance = checked(distance + movement);
            position = target;
        }

        return distance;
    }

    private static ReadOnlySpan<char> Validate(string input)
    {
        ReadOnlySpan<char> instructions = input.AsSpan().Trim();
        if (instructions.IsEmpty)
        {
            throw new FormatException("The program must contain at least one color instruction.");
        }

        foreach (char instruction in instructions)
        {
            _ = ColorIndex(instruction);
        }

        return instructions;
    }

    private static int[] CountColors(ReadOnlySpan<char> instructions)
    {
        int[] counts = new int[ColorCount];
        foreach (char instruction in instructions)
        {
            int color = ColorIndex(instruction);
            counts[color] = checked(counts[color] + 1);
        }

        return counts;
    }

    private static int ColorIndex(char color) => color switch
    {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        _ => throw new FormatException($"Unknown color instruction: '{color}'.")
    };

    private static int Distance(int from, int to)
    {
        int distance = (to - from + ColorCount) % ColorCount;
        return distance == 0 ? ColorCount : distance;
    }
}
```

</details>
