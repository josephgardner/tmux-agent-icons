# tmux Agent Icons

See what your coding agents are doing without leaving tmux.

![tmux status bar showing agent state icons](screenshot.png)

| Icon | State |
| --- | --- |
| 🧠 | working |
| ✋ | waiting for you |
| 💤 | idle |
| 🔄 | headless Claude work |

The plugin reads Codex activity from the pane title and uses lifecycle hooks for Claude Code and OpenCode. It needs no polling or background service of its own.

## Install

### tmux

With [TPM](https://github.com/tmux-plugins/tpm):

```tmux
set -g @plugin 'josephgardner/tmux-agent-icons'
```

Reload tmux, then press `prefix + I`. The plugin prepends the icons to your existing window format. Requires tmux 3.2+.

### Claude Code

```sh
claude plugin marketplace add josephgardner/tmux-agent-icons
claude plugin install tmux-agent-icons@tmux-agent-icons
```

### Codex

The tmux plugin reads Codex's default terminal title as soon as `codex` is running in a pane. If you customize the title, keep `activity` first and leave progress animations enabled.

For a Codex setup without activity in its title, you can use the hook integration. Add this to your tmux config.

```tmux
set -g @tmux_agent_icons_codex_source hooks
```

Install the helper and hook definitions. If you already have a `~/.codex/hooks.json`, merge the entries into it.

```sh
raw=https://raw.githubusercontent.com/josephgardner/tmux-agent-icons/main
mkdir -p ~/.local/bin ~/.codex
curl -fsSL "$raw/tmux-agent-state.sh" -o ~/.local/bin/tmux-agent-state
chmod +x ~/.local/bin/tmux-agent-state
curl -fsSL "$raw/codex-hooks.json" -o ~/.codex/tmux-agent-icons-hooks.json
```

For a new hook setup, rename the downloaded file to `~/.codex/hooks.json`. Run `/hooks` to review and trust the hooks. Launch `codex --no-daemon` when using this mode so the hooks inherit the originating terminal's tmux environment.

### OpenCode

Requires OpenCode v2+ (the `plugin add` command, the `::path:` git selector, and the `@opencode/plugin` API).

```sh
opencode plugin add 'github:josephgardner/tmux-agent-icons#main::path:opencode'
```

## Restore Claude sessions

With [tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect), each Claude pane can come back as the same conversation instead of a new one. Add `claude` to `@resurrect-processes`, keeping anything you already list there, and set the save hook:

```tmux
set -g @resurrect-processes 'claude'
set -g @resurrect-hook-post-save-layout '~/.tmux/plugins/tmux-agent-icons/tmux-agent-resurrect.sh'
```

Adjust the path if TPM installs plugins elsewhere. If you already use that hook, call this script from yours with the same argument. A session is recorded when it starts, so sessions running before you install the Claude plugin are saved as they were launched. A pane restores as `claude --resume <id>`; other flags it was launched with are not kept.

## How it works

The tmux plugin renders a status icon for each agent pane in a window. For Codex it reads tmux's `pane_title`, which the terminal client updates independently of the shared app-server. Claude Code, OpenCode, and Codex in hook mode write pane-local tmux options (`@claude_state`, `@opencode_state`, and `@codex_state`).

Claude's non-interactive `-p`/SDK sessions use `@claude_post`, so background work cannot overwrite the interactive session's state.

Interactive Claude sessions also write `@claude_session` and `@claude_transcript`, their session id and transcript path. The resurrect hook saves each Claude pane's command as `claude --resume <id>`, or as plain `claude` when nobody has typed in it yet, since an empty session cannot be resumed.
