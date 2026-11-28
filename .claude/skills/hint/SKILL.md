---
name: hint
description: Give a graduated hint on an Advent of Code puzzle the user is stuck on. Use when the user asks for a hint, says they're stuck, or runs /hint [year] [day].
argument-hint: "[year] [day]"
effort: high
---

The user is stuck on a puzzle: $ARGUMENTS (if no year or day is given, ask, or infer from recent conversation).

1. **Gather context silently.**
   - Read `.claude/learning-log.md` if it exists.
   - Find their solution in `Sources/AdventOfCode<year>/Solutions/` (files are named `<DD>_<Title>.swift`).
   - Look for cached puzzle text in `Data/<year>/`. If there isn't any, ask them to paste the puzzle description. Don't rely on memory.
   - Look at the input in `Data/<year>/day<N>`. Note whether it's more constrained than the puzzle text requires: special structure, small bounds, cycles, a single path, and so on. If they're stuck because they're solving the general case, a hint like "look closely at your input" is often the most useful rung-1 hint. Escalate that line of hints the same way.

2. **Figure out which rung they're on.** If this is the first hint for this puzzle in the conversation, start at rung 1. If you've already given hints for this puzzle, go up exactly one rung.
   1. A pointer that directs attention somewhere useful. It can be a statement ("take a look at…", "consider how…") or a question. Prefer statements over quiz-style questions.
   2. A nudge toward a way of looking at the problem.
   3. A named technique, algorithm, or data structure (without saying how it applies).
   4. An outline of the approach in prose.
   5. The full idea, in prose, only if they explicitly ask for it.

   If you don't know where they're stuck, your first move is to ask what they've tried and where their reasoning stops. That counts as rung 0.

3. **Reply without filler, but never with missing reasoning** (see the CLAUDE.md section on explaining). Give one hint at the current rung, connected to what they just said. If they've clearly been stuck for a while, make it more direct and concrete. Don't pose a riddle. Say which rung it is (e.g. "Hint 2/5"), so they know there's more if they want it. No code. No offers to implement.

4. If the session ends with them learning something, add a one-or-two-line entry to `.claude/learning-log.md` under the right year and day.
