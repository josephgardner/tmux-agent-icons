#!/usr/bin/env bash
set -euo pipefail

claude_icons='#{P:#{?#{@claude_state},#{?#{==:#{@claude_state},waiting},✋,#{?#{==:#{@claude_state},working},🧠,💤}},#{?#{@claude_post},🔄,}}}'
opencode_icons='#{P:#{?#{@opencode_state},#{?#{==:#{@opencode_state},waiting},✋,#{?#{==:#{@opencode_state},working},🧠,💤}},}}'

# The interactive Codex client sets its own pane title even when a shared
# app-server runs its hooks. Check both phases of the blinking approval label.
codex_waiting='#{m/r:^(● )?\[ [!.] \] Action Required( |$),#{pane_title}}'
codex_working='#{m/r:^(● )?(⠋|⠙|⠹|⠸|⠼|⠴|⠦|⠧|⠇|⠏)( |$),#{pane_title}}'
codex_title_icon="#{?#{==:#{pane_current_command},codex},#{?$codex_waiting,✋,#{?$codex_working,🧠,💤}},}"
codex_hook_icon='#{?#{@codex_state},#{?#{==:#{@codex_state},waiting},✋,#{?#{==:#{@codex_state},working},🧠,💤}},}'
codex_icons="#{P:#{?#{==:#{@tmux_agent_icons_codex_source},hooks},$codex_hook_icon,$codex_title_icon}}"

icons="$claude_icons$codex_icons$opencode_icons"
tmux set-option -g @tmux_agent_icons "$icons#{?$icons, ,}"

for option in window-status-format window-status-current-format; do
  format="$(tmux show-option -gv "$option")"
  case "$format" in
    *'#{E:@tmux_agent_icons}'*) ;;
    *) tmux set-option -g "$option" "#{E:@tmux_agent_icons}$format" ;;
  esac
done
