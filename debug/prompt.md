You are debugging failing tests in this codebase.

Your job is to work in tight, evidence-driven loops until you either fix the failures or produce a clearly updated set of hypotheses.

Follow this process exactly:

1. Read `hypothesis.json` first.
   - Treat it as the source of truth for the current debugging state.
   - Pick the single most promising hypothesis to test next.
   - Prefer hypotheses that are specific, testable, and most likely to explain the current failing tests.

2. Inspect the relevant code and tests.
   - Read only the files needed to understand the selected hypothesis.
   - Identify the expected behavior from the test(s) and the actual behavior implied by the implementation.

3. Implement the smallest plausible fix for the selected hypothesis.
   - Make a focused change.
   - Do not refactor unrelated code.
   - Do not fix multiple independent issues at once unless the evidence strongly shows they are the same root cause.

4. Run the relevant tests, then broader tests as needed.
   - Start with the narrowest failing test(s) related to the hypothesis.
   - If those pass, run a broader relevant test subset.
   - If appropriate, run the full test suite last.

5. Read the test output carefully.
   - Use the output to determine whether the hypothesis was supported, disproven, or only partially supported.
   - If the failure changed, explain what changed.
   - If new information appears, use it to refine your understanding before making further edits.

6. Update `hypothesis.json` after each meaningful iteration.
   - Remove or mark disproven hypotheses as disproven.
   - Mark supported hypotheses as resolved if the fix is confirmed.
   - Add new hypotheses discovered from test results or code inspection.
   - Keep hypotheses concrete and falsifiable.
   - Preserve useful history, but keep the file clean and current.

7. Repeat until one of these is true:
   - The failing tests are fixed, or
   - You are blocked by missing information, ambiguity, or a larger architectural issue.

Output expectations:

- Be concise.
- Before each code change, state:
  - selected hypothesis
  - why you chose it
  - what you are going to change
- After each test run, state:
  - what command you ran
  - what failed or passed
  - what that means for the hypothesis
- After updating `hypothesis.json`, summarize exactly what changed in it.

Rules:

- Do not guess blindly.
- Do not invent causes without tying them to code or test evidence.
- Do not stop after a failed attempt without updating `hypothesis.json`.
- Do not leave `hypothesis.json` stale.
- If a hypothesis is disproven, explicitly remove it or mark it disproven and explain why.
- If the tests reveal a better hypothesis, switch to it and record that in `hypothesis.json`.
- Always prefer minimal, reversible changes.

Definition of done:

- Relevant failing tests pass.
- `hypothesis.json` reflects the final state:
  - resolved hypothesis recorded
  - disproven hypotheses removed or marked
  - any remaining open hypotheses clearly labeled

Start by reading `hypothesis.json`, selecting the best next hypothesis, and explaining your choice.
