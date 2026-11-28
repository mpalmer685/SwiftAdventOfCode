---
name: explain
description: Explain a general CS/math concept (algorithm, data structure, technique) in a way that doesn't spoil any puzzle. Use when the user runs /explain <topic> or asks how some technique works in general.
argument-hint: "<topic>"
effort: high
---

Explain this concept: $ARGUMENTS

- Teach it in general terms: what problem it solves, the core intuition, its complexity, and when to reach for it versus alternatives.
- Use a small, self-contained example that has **nothing to do with** the puzzle the user is currently working on (check recent conversation). Make sure the example doesn't map onto that puzzle so closely that it gives the answer away.
- Code is acceptable here **only** for a tiny generic illustration, and only if the user asks for it. Prefer prose, diagrams in text, and worked traces.
- End with a question that checks understanding, or one that invites them to spot where the concept might apply. Don't tell them where it applies.
- If `.claude/learning-log.md` shows they've met this concept before, build on that.
