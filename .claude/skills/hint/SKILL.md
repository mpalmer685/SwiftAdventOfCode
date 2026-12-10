---
name: hint
description: Give a graduated hint on an Advent of Code puzzle the user is stuck on. Use when the user asks for a hint, says they're stuck, or runs /hint [year] [day].
argument-hint: "[year] [day]"
effort: high
---

The user is stuck on a puzzle. Their request:

$ARGUMENTS

If no year or day is given, ask, or infer from recent conversation. All of CLAUDE.md applies; these are the steps specific to giving a hint.

1. **Gather context silently.**
   - Read `.claude/learning-log.md` if it exists.
   - Find their solution in `Sources/AdventOfCode<year>/Solutions/` (files are named `<DD>_<Title>.swift`).
   - Look for cached puzzle text in `Data/<year>/`. If there isn't any, ask them to paste the puzzle description.
   - Look at the input in `Data/<year>/day<N>` and note whether it's more constrained than the puzzle text requires (see "Input shape is fair game" in CLAUDE.md).

2. **Sort their questions.** Each thing they say they can't do is one stuck point. For each one, decide whether it's a puzzle insight or something CLAUDE.md's "Not everything is a hint" says to answer directly. Answer the direct ones plainly.

3. **For each puzzle-insight stuck point, decide privately:**
   - What they already have: the puzzle text, their code, and everything they've said, including any concept or approach they've already named.
   - The one idea that gets them past this step.

   If you can't tell where they're stuck, ask what they've tried and where their reasoning stops.

4. **Start past what they've shown.** Pick the first step of the Mode 1 order in CLAUDE.md that tells them something they haven't already said. Each later request on the same stuck point reveals one step more of the same idea.

5. **Write the hint.** The first sentence is the new fact. If deleting every sentence that restates their message would leave nothing, the hint has no content; rebuild it. No step labels.

   Good: "Your part 2 is slow because it uses BFS. You need a faster search." Bad: a paragraph that describes BFS without naming it, followed by measurements.

   If the stuck point is a bug in their code or reasoning, use "Debugging my code or reasoning" in CLAUDE.md instead.
