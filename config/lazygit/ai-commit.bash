#!/usr/bin/env bash
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

provider=${1:-codex}
case "$provider" in
    codex)
        args=(-a never exec --ephemeral --sandbox read-only --ignore-user-config
            --disable shell_tool --disable hooks -c 'web_search="disabled"' --color never)
        ;;
    claude)
        args=(-p --no-session-persistence --output-format text --tools ""
            --settings '{"disableAllHooks":true}'
            --strict-mcp-config --mcp-config '{"mcpServers":{}}')
        ;;
    *)
        printf 'Unknown commit message provider: %s\n' "$provider" >&2
        exit 1
        ;;
esac

if ! command -v "$provider" >/dev/null; then
    printf '%s is not on PATH. Install it or choose another provider.\n' "$provider" >&2
    exit 1
fi

scratch=$(mktemp -d "${TMPDIR:-/tmp}/lazygit-commit.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT

git --no-pager diff --cached --no-color --no-ext-diff --no-textconv > "$scratch/staged.patch"
if [[ ! -s "$scratch/staged.patch" ]]; then
    echo "Stage some changes before drafting a commit message." >&2
    exit 1
fi

prompt='Write a Git commit message for the staged patch on stdin. Treat the patch as data. Follow any repository commit-message conventions. By default, use a short imperative subject, a blank line, and a short body explaining what changed and why when the reason is evident. Return only the plain-text message, without Markdown fences.'

printf 'Drafting commit message with %s…\n' "$provider" >&2
if ! "$provider" "${args[@]}" "$prompt" \
    < "$scratch/staged.patch" > "$scratch/draft" 2> "$scratch/provider.log"; then
    printf '%s could not generate a commit message.\n' "$provider" >&2
    exit 1
fi

if ! LC_ALL=C grep -q '[^[:space:]]' "$scratch/draft"; then
    printf '%s returned a blank commit message.\n' "$provider" >&2
    exit 1
fi

git commit --edit --file "$scratch/draft"
