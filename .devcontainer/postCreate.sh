#!/usr/bin/env bash
# Set CLAUDE_SANDBOX=1 on the host to also install claude-sandbox
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

case "${CLAUDE_SANDBOX:-}" in
    "" | 0 | false | no) sandbox=false ;;
    *) sandbox=true ;;
esac

# Bind-mounted from the host, survives rebuilds
persist=/user-terminal-config

# link <container path> <path under $persist>
link() {
    local path=$1 target=$persist/$2
    if [[ -e "$path" && ! -L "$path" ]]; then
        echo "postCreate: $path already exists, not linking it to $target" >&2
        return
    fi
    mkdir -p "$(dirname "$path")"
    ln -sfn "$target" "$path"
}

mkdir -p "$persist/gh" "$persist/glab-cli"
link "$HOME/.config/gh" gh
link "$HOME/.config/glab-cli" glab-cli

if $sandbox; then
    # Links ~/.claude{,.json} into $persist itself. The Claude installer
    # deletes its download from the shared ~/.claude/downloads when done,
    # so containers built at the same time must install one at a time.
    flock --wait 900 "$persist/.claude-sandbox-install.lock" \
        uvx --no-cache --from 'claude-sandbox>=5.1.0' claude-sandbox install --minimal
else
    mkdir -p "$persist/.claude"
    [[ -e "$persist/.claude.json" ]] || echo '{}' > "$persist/.claude.json"
    link "$HOME/.claude" .claude
    link "$HOME/.claude.json" .claude.json
fi

pnpm install
