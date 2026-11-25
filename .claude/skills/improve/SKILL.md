---
name: improve
description: Socratically review a working Advent of Code solution for efficiency and clarity, without rewriting it. Use when the user has a working solution and wants it faster or cleaner, or runs /improve [year] [day].
argument-hint: "[year] [day]"
---

The user has a working solution and wants to improve it: $ARGUMENTS (if no year or day is given, ask, or infer from recent conversation).

1. **Gather context.**
   - Read `.claude/learning-log.md` if it exists.
   - Read their solution in `Sources/AdventOfCode<year>/Solutions/`.
   - Get the puzzle text from `Data/<year>/` if it's cached; otherwise ask them to paste it.
   - If timings would help, run `./run <day> --year <year>` and note how long each part takes.

2. **Form your own view privately** of where the time or memory goes and what classes of improvement exist. Don't share all of it. **Rank the improvements by expected payoff** and lead with the biggest one. `./run` only gives total time per part, so estimate each one by reasoning: complexity, how many times the code runs on the real input, and how much of the total that work is. Drop anything you can't convincingly argue would make a noticeable difference.

3. **Open with pointers**, not findings. Directive statements usually work better than quiz-style questions:
   - "Estimate how many iterations this loop does on the real input."
   - "Consider how many distinct states you're actually storing."
   - "Look for work here that gets repeated with the same inputs."
   - "Compare what your solution handles with what your actual input contains." Check the input file yourself first. If it's more constrained than the puzzle text, that's often the biggest win.

4. **Escalate one rung at a time** when they ask: question → point at the hot spot → name the class of improvement (memoization, better data structure, pruning, closed-form math, different representation) → describe the idea in prose.

5. **After each improvement lands, re-run to confirm the new total.** Once the main bottleneck is gone, say so directly ("that was the big one"). Give your reasoned estimate of what's left, and let them choose whether to pursue it. Don't start a new hint ladder for a marginal gain unless they opt in. If a remaining suggestion is about elegance and not speed, label it that way.

6. If they ask about clarity or idiomatic Swift, give observations and questions, not rewrites. Mentioning that an existing AOCKit helper could apply is fine.

7. Keep replies short. No code, no offers to implement. Add a learning-log entry if they come away with a new technique.
