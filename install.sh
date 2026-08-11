#!/usr/bin/env bash
#
# agent-rules installer
#
# Installs a set of engineering rules into whichever of Claude Code, Codex,
# and Cursor are present on this machine.
#
#   ./install.sh              install globally for every detected agent
#   ./install.sh --project    also write project-level rules into $PWD
#   ./install.sh --uninstall  remove everything this script installed
#
# Idempotent: re-running replaces its own files and never duplicates the
# blocks it adds to CLAUDE.md / AGENTS.md.

set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
START="<!-- agent-rules:start -->"
END="<!-- agent-rules:end -->"

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
CURSOR_DIR="$HOME/.cursor"

MODE="install"
PROJECT=0
for arg in "$@"; do
	case "$arg" in
	--uninstall) MODE="uninstall" ;;
	--project) PROJECT=1 ;;
	-h | --help)
		sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
		exit 0
		;;
	*)
		echo "unknown option: $arg" >&2
		exit 1
		;;
	esac
done

shopt -s nullglob
RULES=("$SRC"/rules/*.md)
shopt -u nullglob
if [ "${#RULES[@]}" = "0" ]; then
	echo "no rules found in $SRC/rules/" >&2
	exit 1
fi

say() { printf '  %s\n' "$*"; }

has_block() { grep -qF "$START" "$1" 2>/dev/null; }

drop_block() {
	local file="$1" tmp
	[ -f "$file" ] || return 0
	has_block "$file" || return 0
	tmp="$(mktemp)"
	# Delete the marker block, collapse the blank-line run it leaves, and drop
	# trailing blanks so repeated cycles do not creep the file downward.
	sed "/$START/,/$END/d" "$file" |
		awk 'NF { if (blank && seen) print ""; blank=0; seen=1; print; next } { blank=1 }' >"$tmp"
	mv "$tmp" "$file"
	say "removed block from $file"
}

put_block() {
	local file="$1" body="$2"
	[ -f "$file" ] || touch "$file"
	has_block "$file" && drop_block "$file"
	printf '\n%s\n%s\n%s\n' "$START" "$body" "$END" >>"$file"
	say "wrote block into $file"
}

# Cursor rules are .mdc with YAML frontmatter. One file per rule, so each shows
# up separately in Cursor's rule picker.
write_mdc() {
	local rule="$1" dir="$2" base desc
	base="$(basename "$rule" .md)"
	# First heading doubles as the description shown in the picker.
	desc="$(grep -m1 '^# ' "$rule" | sed 's/^# //')"
	mkdir -p "$dir"
	{
		printf -- '---\n'
		printf 'description: %s\n' "$desc"
		printf 'alwaysApply: true\n'
		printf -- '---\n\n'
		cat "$rule"
	} >"$dir/$base.mdc"
	say "rule   -> $dir/$base.mdc"
}

# ---------------------------------------------------------------- uninstall
if [ "$MODE" = "uninstall" ]; then
	echo ""
	echo "Removing agent-rules"
	echo ""
	for rule in "${RULES[@]}"; do
		base="$(basename "$rule" .md)"
		rm -f "$CLAUDE_DIR/rules/$base.md"
		rm -f "$CURSOR_DIR/rules/$base.mdc"
		rm -f "$PWD/.cursor/rules/$base.mdc"
	done
	say "removed rule files"
	drop_block "$CLAUDE_DIR/CLAUDE.md"
	drop_block "$CODEX_DIR/AGENTS.md"
	echo ""
	echo "Done. Your own files were left alone apart from the marker blocks."
	echo ""
	exit 0
fi

# ------------------------------------------------------------------ install
found=0
echo ""
echo "Installing agent-rules (${#RULES[@]} rules)"
echo ""

if [ -d "$CLAUDE_DIR" ]; then
	found=1
	echo "Claude Code"
	mkdir -p "$CLAUDE_DIR/rules"
	imports=""
	for rule in "${RULES[@]}"; do
		base="$(basename "$rule" .md)"
		cp "$rule" "$CLAUDE_DIR/rules/$base.md"
		say "rule   -> $CLAUDE_DIR/rules/$base.md"
		imports="${imports}@rules/${base}.md"$'\n'
	done
	# Claude resolves @ imports relative to the importing file.
	put_block "$CLAUDE_DIR/CLAUDE.md" "${imports%$'\n'}"
	echo ""
fi

if [ -d "$CODEX_DIR" ]; then
	found=1
	echo "Codex"
	# Inlined rather than @-imported: Codex's import behaviour is undocumented,
	# and an import that silently fails to resolve is worse than a long file.
	body=""
	for rule in "${RULES[@]}"; do
		body="${body}$(cat "$rule")"$'\n\n'
	done
	target="$CODEX_DIR/AGENTS.md"
	# Codex reads only the FIRST non-empty global instruction file it finds.
	[ -s "$CODEX_DIR/AGENTS.override.md" ] && target="$CODEX_DIR/AGENTS.override.md"
	put_block "$target" "${body%$'\n\n'}"
	echo ""
fi

if [ -d "$CURSOR_DIR" ]; then
	found=1
	echo "Cursor"
	for rule in "${RULES[@]}"; do
		write_mdc "$rule" "$CURSOR_DIR/rules"
	done
	say "note: Cursor loads these by walking up from the workspace, so they"
	say "      reach repos under \$HOME only. Use --project elsewhere."
	echo ""
fi

if [ "$PROJECT" = "1" ]; then
	echo "This project ($PWD)"
	for rule in "${RULES[@]}"; do
		write_mdc "$rule" "$PWD/.cursor/rules"
	done
	echo ""
fi

if [ "$found" = "0" ]; then
	echo "No agent config directory found."
	echo "Looked for: $CLAUDE_DIR, $CODEX_DIR, $CURSOR_DIR"
	exit 1
fi

echo "Done. Restart any running agent session to pick these up."
echo ""
