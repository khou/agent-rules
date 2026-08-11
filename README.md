# agent-rules

Four engineering rules for coding agents, installed into Claude Code, Codex, and
Cursor at once.

```bash
git clone https://github.com/khou/agent-rules
cd agent-rules
./install.sh
```

## The rules

| Rule | What it changes |
|---|---|
| [response-shape](rules/response-shape.md) | Lead with the result. No preamble, no recap, no closer. Numbered steps, concrete units. |
| [verification](rules/verification.md) | No completion claim without a command and its output in the same message. |
| [testing](rules/testing.md) | Test first, fewer tests, and assertions that would actually fail on a real bug. |
| [change-discipline](rules/change-discipline.md) | Build the least that works. Every line traces to the request. Git writes need permission. |

They are deliberately about *how work is reported and verified*, not about any
particular language or framework. Nothing here references a specific workflow
tool, so the rules stay true whatever you build with.

Take the ones you want. They are independent files.

## What gets installed where

| Agent | Location |
|---|---|
| Claude Code | `~/.claude/rules/*.md`, `@`-imported from `CLAUDE.md` |
| Codex | inlined into `~/.codex/AGENTS.md` |
| Cursor | `~/.cursor/rules/*.mdc` with `alwaysApply: true` |

These are the config directories the CLI and desktop app share, so installing
once covers both.

Everything added to a file you wrote is wrapped in `<!-- agent-rules:start -->`
markers, so `--uninstall` takes it back out without touching your own prose.

Claude gets `@` imports because its relative-path syntax is reliable. Codex gets
the rules inlined instead, because its import behaviour is undocumented and an
import that silently fails to resolve is worse than a long file.

**Cursor caveat:** Cursor finds `~/.cursor/rules/*.mdc` by walking up from the
workspace, so user-level rules reach everything under your home directory and
nothing outside it. For a repo elsewhere, run `./install.sh --project` inside it.

## Uninstall

```bash
./install.sh --uninstall
```

## Related

[plain-english](https://github.com/khou/plain-english) does the same thing for
prose style, and adds a `/plain` command.

## License

MIT
