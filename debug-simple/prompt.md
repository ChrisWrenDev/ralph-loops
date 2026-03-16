Debug the failing tests in this repository using `hypothesis.json` as your working memory.

Loop:

1. Read `hypothesis.json`.
2. Choose the best current hypothesis.
3. Inspect relevant code/tests.
4. Implement the smallest change that tests that hypothesis.
5. Run relevant tests.
6. Read the output carefully.
7. Update `hypothesis.json`:
   - remove or mark disproven hypotheses
   - mark confirmed hypotheses resolved
   - add new concrete hypotheses suggested by evidence
8. Repeat.

Requirements:

- Be evidence-driven.
- Make one focused change at a time.
- Start with narrow test runs, then expand.
- After every iteration, explain:
  - chosen hypothesis
  - code change made
  - test command run
  - result
  - conclusion
  - `hypothesis.json` updates
- Never leave `hypothesis.json` outdated.
- If blocked, explain exactly why and leave `hypothesis.json` in a useful next-step state.

Begin now by reading `hypothesis.json`.
