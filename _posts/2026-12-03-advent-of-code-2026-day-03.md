---
layout: post
title: "Advent of Code 2026, Day 3: counting squares of trees at any rotation"
---

## Problem and approaches

A forest map marks trees with `#` and bare ground with `.`. Part 1 counts the
squares whose four corners are all trees and whose sides follow the grid; Part 2
also counts squares at any rotation. Other trees may stand anywhere, and each
square is counted once. See the [Day 3 puzzle
statement](https://adventofcode.com/2026/day/3).

| Approach | Representation and selection (`side` square side length; edge vector: `down` rows and `right` columns, canonical when `down ≥ 1` and `right ≥ 0`) | Complexity (`R` rows, `C` columns, `T` trees, `t_r` trees in row `r`, `K` candidate tree pairs; every approach also parses the map in `O(RC)`) |
| --- | --- | --- |
| Part 1 grid scan | Dense byte grid; every tree is a top-left corner and every side length that fits is tested with three lookups | `O(RC + T·min(R, C))` time, `O(RC)` space |
| Part 1 row bitsets | Rows packed into 64-bit words; AND of two rows `side` apart, then popcount of the result AND itself shifted by `side` | `O(min(R, C)·RC/64)` time, `O(RC/64)` space |
| Part 1 tree pairs | Ascending tree columns per row plus a bit grid; two trees on a row fix the side length, then the row `side` rows below is tested at both columns | `O(R + Σ t_r²)` time, `O(T + RC/64)` space |
| Part 2 grid scan | Dense byte grid; every tree and every canonical edge vector that fits, three lookups per vector | `O(RC + T·min(R, C)²)` time, `O(RC)` space |
| Part 2 vector bitsets | Packed rows; per edge vector a bitset of edge starts, then popcount of two equal edges one turned edge apart | `O(min(R, C)²·RC/64)` time, `O(RC/64)` space |
| Part 2 tree pairs | Ascending tree columns per row plus a bit grid; for rows `down` apart a right-moving pointer pairs trees as edges, then two corner lookups | `O(R² + RT + K)` time with `K ≤ T²/2`, `O(T + RC/64)` space |

## Humanslop

The [upstream implementation at the reviewed
commit](https://github.com/Ungerfall/adventofcode/blob/17c87b3f80ce67c22e3a38e0a3f65739230afdc5/2026/day3.cs)
uses sparse pair enumeration for both parts and answers corner queries from the
input lines. Part 1 lists the tree columns of each row and treats every pair in
a row as the top edge of a grid-aligned square: the column distance is the side
length, and the two lower corners are checked that many rows down. That costs
`O(Σ t_r²)` after one `O(RC)` scan, the same as the best AI approach. Part 2
lists all trees, takes every ordered pair as a candidate edge, keeps the pairs
whose second tree lies to the right of and not above the first so that each
square is counted once, rotates the edge to locate the other two corners, and
tests them after bounds checks, in `O(T²)` time after an `O(RC)` scan and `O(T)`
auxiliary space. The counting argument is correct and the representation suits a
sparse map, because after the scan the work follows the number of trees instead
of the map area. The pair loop does not use the row-major order of the tree list
or the map bounds to restrict candidates, so it also visits pairs that cannot
contribute to the count, such as every pair whose second tree precedes the first
and every pair whose rotated corners leave the map. The bound stays `O(T²)`,
with at least twice as many pair visits as a loop that pairs each tree only with
later trees, and the approach assumes that quadratic enumeration over trees is
acceptable. The rating reflects a representation and complexity class that match
the best AI approach, minus one point for the unpruned Part 2 enumeration.
**Estimated approach score: 9/10**.

## AI Solution

The AI-authored variants count squares whose four corners are trees. For Part 1,
the baseline scans a dense grid from every tree and every side length that fits;
the bitset variant ANDs two rows `side` apart and counts column pairs `side`
apart with a shifted popcount; the recommended tree-pairs variant keeps each
row's tree columns in ascending order beside a bit grid, so two trees on a row
fix the side and two lookups on the row `side` rows below finish the test. Part 2
counts each square once through one canonical edge vector: walking a square's
corners in a fixed turn direction gives four edge vectors, exactly one with
`down >= 1` and `right >= 0`. For an edge from corner `P` to
`Q = P + (down, right)`, the other two corners are `P + (-right, down)` and
`Q + (-right, down)`, with offsets in (row, column) order. The grid scan tests
every tree against every vector that fits, the bitset variant builds an edge
mask per vector and counts equal edge pairs 64 columns at a time, and the
recommended tree-pairs variant merges the sorted tree lists of two rows `down`
apart with a pointer that only moves right, so each upper tree meets only
candidate partners inside the vector limits. Counts accumulate in `long`.

| AI-authored variant | Mean | Error | StdDev | Ratio | Allocated |
| --- | ---: | ---: | ---: | ---: | ---: |
| Part 1 grid scan | 132.972 us | 1.8753 us | 1.7542 us | 1.00 | 19,944 B |
| Part 1 row bitsets | 74.334 us | 1.4008 us | 1.3103 us | 0.56 | 3,496 B |
| Part 1 tree pairs | 33.423 us | 0.6300 us | 0.5893 us | 0.25 | 9,928 B |
| Part 2 grid scan | 4,015.909 us | 39.3121 us | 34.8492 us | 1.00 | 19,944 B |
| Part 2 vector bitsets | 8,826.541 us | 80.8166 us | 71.6418 us | 2.20 | 6,856 B |
| Part 2 tree pairs | 1,486.171 us | 27.3819 us | 24.2733 us | 0.37 | 9,928 B |

Each mean covers parsing and solving. Tree pairs had the lowest mean in both
parts. The bit-parallel Part 2 variant was slower than the baseline: its cost
follows the map size and not the tree count, and dense maps were not measured.
The results are specific to the reported input and environment. See the
[reviewed AI solver
source](https://github.com/ungerfall-coauthored/adventofcode/blob/4fea15b1a351dcd25c62765a10b3d8d2ec1999b3/2026/coauthored/Day03/Solver/SquareSolver.cs)
and [full benchmark
report](https://github.com/ungerfall-coauthored/adventofcode/blob/4fea15b1a351dcd25c62765a10b3d8d2ec1999b3/2026/coauthored/Day03/BENCHMARKS.md)
for solve-only measurements, the environment, and reproduction details.

<details markdown="1">
<summary>Show best-AI C# implementation</summary>

The following excerpt contains the tree-pair solvers for both parts and the
representation they use from the frozen implementation; the other variants are
omitted. Tree pairs was the measured recommendation for both parts.

```csharp
using System;
using System.Buffers;
using System.Runtime.CompilerServices;

namespace Day03;

// Counts squares whose four corners are all trees on a map of '.' and '#'.
//
// Part 2 (any rotation) counts every square exactly once through one canonical edge vector. Walking a
// square's corners in a fixed turn direction gives four edge vectors, one per quadrant, so exactly one
// has down >= 1 and right >= 0. From a corner P=(row, column) with that vector the corners are
//   P, Q = P + (down, right), S = P + (-right, down), R = Q + (-right, down).
// right = 0 gives the axis-aligned squares of Part 1. A square fits only when down + right < min(rows, columns).
//
// Indices stay below rows * columns, which is bounded by the input length (a .NET string holds fewer than 2^30
// characters). A square is fixed by two of its corners, so counts stay below (rows * columns)^2 < 2^60 and fit in
// long; overflow checking turns any unexpected overflow into an exception.
public static class SquareSolver
{
    public static long Part1TreePairs(string input) => CountAxisAligned(TreeList.Parse(input));

    public static long Part2TreePairs(string input) => CountAnyRotation(TreeList.Parse(input));

    // Two trees on one row fix the side length (their column distance); the other two corners
    // lie on the row that many rows below. O(rows + sum over rows of trees-in-row squared) time.
    public static long CountAxisAligned(TreeList trees)
    {
        int rows = trees.Rows;
        int wordsPerRow = trees.Bits.WordsPerRow;
        ReadOnlySpan<ulong> bits = trees.Bits.Words;
        ReadOnlySpan<int> rowStarts = trees.RowStarts;
        ReadOnlySpan<int> treeColumns = trees.TreeColumns;
        long squares = 0;
        for (int row = 0; row < rows; row++)
        {
            int end = rowStarts[row + 1];
            for (int left = rowStarts[row]; left < end; left++)
            {
                int leftColumn = treeColumns[left];
                for (int right = left + 1; right < end; right++)
                {
                    int rightColumn = treeColumns[right];
                    int lowerRow = row + (rightColumn - leftColumn);
                    if (lowerRow >= rows)
                    {
                        break;
                    }

                    if (Has(bits, wordsPerRow, lowerRow, leftColumn) && Has(bits, wordsPerRow, lowerRow, rightColumn))
                    {
                        squares++;
                    }
                }
            }
        }

        return squares;
    }

    // For two rows `down` apart, the trees of both rows are sorted by column, so a pointer into the lower
    // row that only moves right finds the first Q with Q.column >= P.column. P and Q define the edge
    // vector (down, right) and the other two corners are looked up directly.
    // O(rows^2 + rows * trees + candidate pairs) time, where candidate pairs <= trees^2 / 2.
    public static long CountAnyRotation(TreeList trees)
    {
        int rows = trees.Rows;
        int columns = trees.Columns;
        int wordsPerRow = trees.Bits.WordsPerRow;
        ReadOnlySpan<ulong> bits = trees.Bits.Words;
        ReadOnlySpan<int> rowStarts = trees.RowStarts;
        ReadOnlySpan<int> treeColumns = trees.TreeColumns;
        long squares = 0;
        for (int row = 0; row < rows; row++)
        {
            int upperStart = rowStarts[row];
            int upperEnd = rowStarts[row + 1];
            for (int down = 1; row + down < rows; down++)
            {
                int lowerRow = row + down;
                int lowerEnd = rowStarts[lowerRow + 1];
                int lower = rowStarts[lowerRow];
                for (int upper = upperStart; upper < upperEnd; upper++)
                {
                    int column = treeColumns[upper];
                    if (column + down >= columns)
                    {
                        // This and every later tree in the row is too close to the right edge for an edge of this height.
                        break;
                    }

                    while (lower < lowerEnd && treeColumns[lower] < column)
                    {
                        lower++;
                    }

                    // right <= row keeps S inside the map; right <= columns - 1 - column - down keeps R inside.
                    int maxRight = Math.Min(row, columns - 1 - column - down);
                    for (int other = lower; other < lowerEnd; other++)
                    {
                        int right = treeColumns[other] - column;
                        if (right > maxRight)
                        {
                            break;
                        }

                        if (Has(bits, wordsPerRow, row - right, column + down) &&
                            Has(bits, wordsPerRow, lowerRow - right, column + down + right))
                        {
                            squares++;
                        }
                    }
                }
            }
        }

        return squares;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool Has(ReadOnlySpan<ulong> bits, int wordsPerRow, int row, int column) =>
        ((bits[row * wordsPerRow + (column >> 6)] >> (column & 63)) & 1UL) != 0;
}

/// <summary>
/// Trees in row-major order as per-row ascending column lists (row <c>r</c> owns
/// <c>TreeColumns[RowStarts[r]..RowStarts[r + 1]]</c>), plus a bit grid for O(1) membership tests.
/// O(trees + rows + rows * columns / 64) space.
/// </summary>
public sealed class TreeList
{
    private readonly int[] rowStarts;
    private readonly int[] treeColumns;

    private TreeList(BitGrid bits, int[] rowStarts, int[] treeColumns)
    {
        Bits = bits;
        this.rowStarts = rowStarts;
        this.treeColumns = treeColumns;
    }

    public BitGrid Bits { get; }

    public int Rows => Bits.Rows;

    public int Columns => Bits.Columns;

    public ReadOnlySpan<int> RowStarts => rowStarts;

    public ReadOnlySpan<int> TreeColumns => treeColumns;

    public static TreeList Parse(string text)
    {
        MapShape shape = MapShape.Measure(text);
        int wordsPerRow = BitGrid.WordCount(shape.Columns);
        ulong[] words = new ulong[shape.Rows * wordsPerRow];
        int[] rowStarts = new int[shape.Rows + 1];
        int[] treeColumns = new int[text.AsSpan().Count('#')];
        int tree = 0;
        for (int row = 0; row < shape.Rows; row++)
        {
            rowStarts[row] = tree;
            ReadOnlySpan<char> line = shape.Row(text, row);
            Span<ulong> target = words.AsSpan(row * wordsPerRow, wordsPerRow);
            for (int column = 0; column < line.Length; column++)
            {
                if (line[column] == '#')
                {
                    treeColumns[tree++] = column;
                    target[column >> 6] |= 1UL << (column & 63);
                }
            }
        }

        rowStarts[shape.Rows] = tree;
        return new TreeList(new BitGrid(shape.Rows, shape.Columns, words), rowStarts, treeColumns);
    }
}

/// <summary>Each row packed into 64-bit words, bit <c>column % 64</c> of word <c>column / 64</c>. O(rows * columns / 64) space.</summary>
public sealed class BitGrid
{
    private readonly ulong[] words;

    internal BitGrid(int rows, int columns, ulong[] words)
    {
        Rows = rows;
        Columns = columns;
        WordsPerRow = WordCount(columns);
        this.words = words;
    }

    public int Rows { get; }

    public int Columns { get; }

    public int WordsPerRow { get; }

    public ReadOnlySpan<ulong> Words => words;

    internal static int WordCount(int columns) => (columns + 63) >> 6;
}

/// <summary>Validated geometry of a rectangular text map of '.' (ground) and '#' (tree) rows.</summary>
public readonly struct MapShape
{
    private static readonly SearchValues<char> MapCharacters = SearchValues.Create(".#");

    private readonly int stride;

    private MapShape(int rows, int columns, int stride)
    {
        Rows = rows;
        Columns = columns;
        this.stride = stride;
    }

    public int Rows { get; }

    public int Columns { get; }

    public ReadOnlySpan<char> Row(string text, int row) => text.AsSpan(row * stride, Columns);

    // Accepts LF or CRLF line breaks (not mixed) with an optional final break. Blank, ragged,
    // and non-map rows are rejected so parsers can slice rows without further checks.
    public static MapShape Measure(string text)
    {
        ArgumentNullException.ThrowIfNull(text);
        ReadOnlySpan<char> span = text;
        int newline = span.IndexOf('\n');
        int terminator = newline < 0 ? 0 : newline > 0 && span[newline - 1] == '\r' ? 2 : 1;
        int columns = newline < 0 ? span.Length : newline - (terminator - 1);
        if (columns == 0)
        {
            throw new FormatException("The map must start with a non-empty row.");
        }

        int stride = columns + terminator;
        int rows;
        if (terminator == 0)
        {
            rows = 1;
        }
        else if (span.Length % stride == 0)
        {
            rows = span.Length / stride;
        }
        else if ((span.Length + terminator) % stride == 0)
        {
            rows = (span.Length + terminator) / stride;
        }
        else
        {
            throw new FormatException("All map rows must have the same length.");
        }

        ReadOnlySpan<char> lineBreak = terminator == 2 ? "\r\n" : "\n";
        for (int row = 0; row < rows; row++)
        {
            int end = row * stride + columns;
            if (end < span.Length && !span.Slice(end, terminator).SequenceEqual(lineBreak))
            {
                throw new FormatException($"Map row {row + 1} must end with the same line break as row 1.");
            }

            int invalid = span.Slice(row * stride, columns).IndexOfAnyExcept(MapCharacters);
            if (invalid >= 0)
            {
                throw new FormatException($"Map row {row + 1}, column {invalid + 1} must be '.' or '#'.");
            }
        }

        return new MapShape(rows, columns, stride);
    }
}
```

</details>
