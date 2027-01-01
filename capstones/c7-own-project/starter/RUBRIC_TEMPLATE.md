# Rubric — [Your tool name]

> Grade the tool you are building. Replace every prompt in brackets. Weights must be positive
> whole numbers that add up to exactly 100. Write what full marks look like in terms someone
> could observe, and say where the evidence will come from.

| Criterion | Weight | What full marks look like | Evidence I will collect |
|---|---:|---|---|
| [Criterion 1 — e.g. Core behaviour] | [25] | [Every functional requirement in the spec passes on the sample data; no extra output on stdout.] | [test cases 1–3 in test.sh; command transcript] |
| [Criterion 2 — e.g. Validation and exit codes] | [15] | [Each bad input in the spec's failure table gets the listed message stream and exit status.] | [test cases 4–8; manual probe of each row] |
| [Criterion 3 — e.g. Safety and file handling] | [15] | [Overwrites go through temp + rename; dry run changes nothing; failed writes leave the original intact; paths with spaces work.] | [test cases 9–11; read-only directory test] |
| [Criterion 4 — e.g. Code quality] | [15] | [Quoted expansions, strict mode, small functions, no eval, ShellCheck clean or suppressions justified.] | [shellcheck output; code review notes] |
| [Criterion 5 — e.g. Tests] | [15] | [test.sh runs offline from a fresh copy, checks happy path plus at least four failures, exits non-zero on failure.] | [fresh-copy run of test.sh; deliberately broken assertion] |
| [Criterion 6 — e.g. Documentation and self-assessment] | [15] | [README gives three runnable examples and exit codes; self-assessment cites evidence for every criterion and justifies any lost marks.] | [README walkthrough; SELF_ASSESSMENT.md] |

**Total: 100**

## Marking scale (keep or adapt)

- **Full weight:** all bullets in "what full marks look like" are demonstrated by evidence.
- **About 70% of the weight:** the behaviour is mostly right with one observable gap, or the
  evidence is incomplete.
- **About 40% of the weight:** partial behaviour, several gaps, or tests that do not run.
- **0:** the criterion is not met or cannot be demonstrated.

## Rules for this rubric

1. Every criterion must be observable by running a command, reading a file or reading test
   output. "Clean code" alone is not observable — name what you will look at.
2. Collect evidence as you go: paste command names and outputs into `SELF_ASSESSMENT.md`.
3. Partial marks need a reason and a number; the sum must add up to your total out of 100.
4. If you revise a criterion after starting to build, note what changed and why in one line
   at the bottom of this file.
