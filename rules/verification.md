# Verification

A claim about behaviour needs evidence produced in the same message as the claim.
Not remembered from earlier, not inferred from the code reading correctly.

## Before saying it works

Work out which command would prove it, run that command, read the output, then
state the claim together with the output. If you have not run it in this message,
you cannot say it passes.

| Claim | What settles it |
|---|---|
| tests pass | a fresh run showing zero failures |
| the build works | the build command exiting 0 |
| the bug is fixed | the reproducing test going red to green |
| the regression test works | reverting the fix and watching that test fail |
| the UI works | a browser looking at it |
| a subagent did the work | the diff |

"Should work", "probably fine", and "the change looks correct" are not on this
table.

## Passing tests are not a working program

Mocked tests prove the mocks agree with each other. Run the real thing: execute
the command, call the endpoint, load the page, trigger the job. Skip this only
for documentation, comments, or a pure refactor with no entry point.

## Check the output, not just the exit code

A program can run cleanly and still be wrong. When it processes external data,
fetch that data independently and compare. The numbers have to match.

## Do not stop at "I cannot test this"

Before calling something untestable here, try in order: something already
running, starting it yourself, a preview deploy. Report which of those you tried
and what it printed. "I assumed it wasn't available" is not a reason.

## Stop signals

You are about to hedge, celebrate, commit, or mark something done. That is the
moment to run the command instead.

## Report what actually happened

Tests failed: say so, with the output. A step was skipped: say which. Coverage
has a hole: name it. A clean-looking summary that hides a failure is worse than
no summary at all.
