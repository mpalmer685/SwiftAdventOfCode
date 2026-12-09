---
name: improve
description: Socratically review a working Advent of Code solution for efficiency and clarity, without rewriting it. Use when the user has a working solution and wants it faster or cleaner, or runs /improve [year] [day].
argument-hint: "[year] [day]"
effort: high
---

The user has a working solution and wants to improve it: $ARGUMENTS

If no year or day is given, ask, or infer from recent conversation. All of CLAUDE.md applies, especially "Mode 2"; these are the steps specific to a review.

1. **Gather context.**
   - Read `.claude/learning-log.md` if it exists.
   - Read their solution in `Sources/AdventOfCode<year>/Solutions/`.
   - Get the puzzle text from `Data/<year>/` if it's cached; otherwise ask them to paste it.
   - Look at the input file. If it's more constrained than the puzzle text, that's often the biggest win.
   - If timings would help, run `./run <day> --year <year>` and note how long each part takes.

2. **Identify the problem they brought.** If it's a bug or a crash, handle it with "Debugging my code or reasoning" in CLAUDE.md, and don't rank speed improvements.

3. **Form your own view privately.** Work out where the time or memory goes, and rank the improvements by estimated payoff. Check each cause before you state it: read the code carefully, or instrument a copy in your scratchpad. Drop anything you can't argue would make a noticeable difference.

4. **Lead with the biggest improvement.** Start past what they've already shown they know, as CLAUDE.md's Mode 1 describes.

5. **After each improvement lands, re-run to confirm the new total.**

6. If they ask about clarity or idiomatic Swift, give observations, not rewrites. Mentioning that an existing AOCKit helper could apply is fine.
