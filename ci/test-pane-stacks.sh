#!/usr/bin/env bash
set -euo pipefail

cargo test -p mux --lib stack
cargo test -p config --lib pane_navigation_actions_are_available_in_lua
cargo test -p wezterm-gui --bin thinkterm-gui pane_shortcuts_can_be_overridden_and_disabled_in_the_config_file
cargo test -p wezterm-gui --bin thinkterm-gui pane_search_includes_hidden_and_renamed_panes_across_tabs_in_one_window
