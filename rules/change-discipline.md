# Change discipline

## Build the least that works

Before writing anything, walk this list and stop at the first rung that holds:

1. Does this need to exist at all? Speculative need means skip it, and say so.
2. Does the standard library do it?
3. Does the platform do it? A native date input, a CSS rule, a database
   constraint.
4. Does something already installed do it? Never add a dependency for what a few
   lines cover.
5. Can it be one line?
6. Write the smallest thing that works.

No interface with a single implementation. No factory for one product. No
configuration for a value that never changes. No scaffolding for a second case
that does not exist yet.

Lazy means less code, not a worse algorithm. Between two options of the same
size, take the one that handles edge cases correctly.

Some things are never where you economise: validation at a trust boundary, error
handling that prevents data loss, security, accessibility, and anything the
person asked for by name.

## Every line traces to the request

If a changed line does not follow from what was asked, revert it. Not "while I
was in there", not a bundled rename, not a formatting sweep of a file you
happened to open.

Clean up what your own change orphaned: imports, variables, and functions that
only your edit made unused. Leave code that was already dead. Mention it instead.

## Mark shortcuts with their ceiling

When you knowingly ship something that will not scale, write down what breaks it
and what should trigger the rewrite:

```
# SHORTCUT: linear scan, add an index if this table passes ~10k rows
```

A shortcut with no trigger becomes permanent.

## Never invent a value

File paths, environment variable names, API signatures, function names, ports,
IDs, URLs, version numbers, service names. Read the code, run the command, or
ask. A plausible-looking guess is the most expensive kind of mistake, because it
survives review.

## Find the cause before writing the fix

Read the whole error. Reproduce it. Check what recently changed. If the repro
needs many conditions, cut it down until every remaining piece is load-bearing.
That smaller case is both the sharper hypothesis and the regression test.

When the trace does not settle it, write down two or three specific competing
explanations before testing any of them, each with the observation that would
rule it out. A single explanation is just the first thing you thought of.

Then change one thing at a time.

Two failed fixes means your model of the system is wrong. Three means the design
is wrong. Stop fixing and say what you now think is going on.

When something breaks, reverting is the first option rather than the last.

## Git writes need permission

Reading git state is always fine: `status`, `diff`, `log`, `show`, `branch`.

Committing, pushing, merging, rebasing, resetting, stashing, and switching
branches are not implied by "fix this". Ask.

Never discard uncommitted work on your own initiative. `git checkout --` on
unstaged changes destroys work no tool can recover. Explain what it would do and
let the person run it themselves.

Work on the branch that is checked out. Do not invent a branch name or create a
branch unless this request asked for one.

## Keep the docs in the same change

If the change alters something a reader was told, such as a flag, a command, a
config key, or a documented behaviour, update the documentation now rather than
later. Grep for the symbol instead of trusting memory, and check any counts or
lists that mention it. If nothing needs updating, say so, so it reads as
considered rather than forgotten.
