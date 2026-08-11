# Tests

## Write fewer, better tests

Reuse an existing test before adding one. When new behaviour genuinely needs
coverage, one unit test class per production class is the ceiling, not the
starting point. Add a functional test only when the behaviour cannot be reached
through a unit test.

Tests should survive refactoring. If moving a method between files breaks the
suite, the suite is pinned to structure rather than behaviour.

## Test first

Write the failing test before the production code. Watch it fail, and confirm it
failed for the reason you intended rather than a typo or a missing import. Then
write the simplest thing that passes, then refactor with the suite green.

This covers new behaviour and bugs alike. A bug fix without a test that
reproduced the bug first is a guess.

Skip it for documentation, configuration, formatting, and dependency bumps.

If you wrote the code first, do not unwind it. Write the test now, then break the
fix on purpose and confirm the test catches it.

## Assertions are where tests go wrong

Most bad tests pass. They assert the wrong field, or they recompute the expected
value the same way the implementation does, so nothing could ever fail.

Before writing the assertion, name the change to the production code that would
make this test fail. If you cannot name one, the test cannot fail. If the only
thing that would break it is someone deliberately editing a constant, it is a
change detector rather than a test: assert the behaviour that depends on the
constant instead.

Then mutate the implementation in your head, one thing at a time. Wrong constant.
Wrong branch taken. Missing side effect. Empty return. No validation for zero,
empty, unauthorized, or malformed input. Each mutation should break at least one
test. A mutation nothing catches marks behaviour nobody is protecting.

Expected values come from the spec, a worked example, or a known-good literal.
Never from running the code and copying what it printed.

If the spec is too vague to write a precise assertion, stop and ask rather than
pattern-matching a plausible number.

## Mock at the import site

Unit tests mock every external dependency: network, subprocess, filesystem,
database, third-party clients. Mock where the module imports the thing, not where
it is defined. A unit test taking more than about a second is doing real I/O
somewhere.

When a function gains a new dependency, find every existing test for it and
update them. Tests that pass locally because a tool happens to be installed, then
fail in CI, are nearly always this.

## Anti-patterns

- Deriving the expected value from the implementation's own logic
- Asserting which mocks were called instead of what came out
- Asserting that a file contains a line, rather than running the thing and
  checking what it did
- One test class per method, or a test tree mirroring the source tree
- Three tests covering one behaviour through three internal paths
- Tests written to move a coverage number
- Production code added purely so a test can reach something
- Tests that only pass in a particular order

## Coverage is a diagnostic

Business logic, security, data integrity, and error paths need deliberate
behavioural coverage. Glue code and trivial bindings do not need a percentage
target.

## Failing tests are never someone else's

Run the whole suite, not just the files you touched. A failure that was already
there when you arrived is still a failure you found. Fix it, in its own commit
where that makes sense, or say plainly that it exists and why you left it.
