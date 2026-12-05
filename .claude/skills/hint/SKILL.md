---
name: hint
description: Give a graduated hint on an Advent of Code puzzle the user is stuck on. Use when the user asks for a hint, says they're stuck, or runs /hint [year] [day].
argument-hint: "[year] [day]"
effort: high
---

The user is stuck on a puzzle. Their request:

$ARGUMENTS

If no year or day is given, ask, or infer from recent conversation.

1. **Gather context silently.**
   - Read `.claude/learning-log.md` if it exists.
   - Find their solution in `Sources/AdventOfCode<year>/Solutions/` (files are named `<DD>_<Title>.swift`).
   - Look for cached puzzle text in `Data/<year>/`. If there isn't any, ask them to paste the puzzle description. Don't rely on memory.
   - Look at the input in `Data/<year>/day<N>`. Note whether it's more constrained than the puzzle text requires: special structure, small bounds, cycles, a single path, and so on. If they're stuck because they're solving the general case, a hint like "look closely at your input" is often the most useful rung-1 hint. Escalate that line of hints the same way.

2. **Pin down the stuck point.** A stuck point is the one specific step they say they can't take, in their words. "How do I search for X" and "what should this loop's bounds be" are different stuck points. Before writing, decide for yourself (not in the reply) two things:
   - What they already know: the puzzle text, plus everything they've said or written.
   - The one idea that gets them past this step.

   If you can't tell where they're stuck, ask what they've tried and where their reasoning stops. That counts as rung 0.

3. **Pick the rung for this stuck point.** The ladder belongs to the stuck point, not the puzzle. A new stuck point, including part 2, starts at rung 1. Another request on the same stuck point goes up exactly one rung.
   1. A pointer that directs attention somewhere useful. It can be a statement ("take a look at…", "consider how…") or a question. Prefer statements over quiz-style questions.
   2. A nudge toward a way of looking at the problem.
   3. A named technique, algorithm, or data structure (without saying how it applies).
   4. An outline of the approach in prose.
   5. The full idea, in prose, only if they explicitly ask for it.

   If the stuck point is a bug in their code (wrong answer or crash), use the "Debugging my code" ladder in CLAUDE.md instead of this one.

   Each rung reveals more of the idea from step 2, never a different idea. Advice that isn't a hint, like "your approach is fine, check your input size," gets no rung label.

4. **Every hint must carry new information, including rung 1.** This is the CLAUDE.md rule, in more detail. Test: could they have written this hint from the puzzle text and what they've already said? If so, it isn't a hint.
   - Don't restate the puzzle's definitions in other words. If they know what the thing is but not how to find it, hint at how to represent it or search for it.
   - Don't assign an exercise whose result is the thing they're stuck on ("work out X and you'll see"). That's a riddle. A rung-1 hint can be small, but it says what you're pointing at and why it's worth looking at.

5. **A rejected hint is a defect, not a request for more.** This is the CLAUDE.md rule, in more detail. Work out how it failed: no new information, aimed at the wrong question, or too vague to act on. Replace it with a hint at the same rung that fixes that problem. Climb only when they ask for more.

6. **Reply without filler, but never with missing reasoning** (see the CLAUDE.md section on explaining). Give one hint at the current rung, connected to what they just said. If they've clearly been stuck for a while, make it more direct and concrete. Say which rung it is (e.g. "Hint 2/5"), so they know there's more if they want it. The label must match the rung the content is actually at. No code. No offers to implement.

7. Update the learning log only as the CLAUDE.md "Learning log" section describes.
