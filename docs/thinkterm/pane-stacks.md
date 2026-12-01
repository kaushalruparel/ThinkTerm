# Pane stack shortcuts and search

These shortcuts apply to the native desktop client:

| Shortcut | Action |
| --- | --- |
| Ctrl+Alt+PageUp | Previous pane in the focused stack |
| Ctrl+Alt+PageDown | Next pane in the focused stack |
| Ctrl+Shift+Alt+PageUp | Move the focused pane tab one place left |
| Ctrl+Shift+Alt+PageDown | Move the focused pane tab one place right |
| Ctrl+Alt+P | Search pane names across tabs |

Cycling follows the second-level tab bar's order and wraps at either end.
It stays within the focused stack when the tab also contains splits, preserves
zoom, and does nothing for a stack with one pane. Ctrl+PageUp/PageDown still
switches top-level tabs; Ctrl+Shift+PageUp/PageDown still reorders them.

The command palette and Settings > Keymap list "Activate previous pane in
stack", "Activate next pane in stack", "Move pane tab one place to the
left", "Move pane tab one place to the right", and "Search panes across
tabs".

## Configure in thinkterm.lua

The Lua module keeps the name `wezterm` for compatibility. Add bindings to
your existing `config.keys` table:

```lua
local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

config.keys = {
  { key = 'PageUp', mods = 'CTRL|ALT', action = act.ActivatePaneInStackRelative(-1) },
  { key = 'PageDown', mods = 'CTRL|ALT', action = act.ActivatePaneInStackRelative(1) },
  { key = 'PageUp', mods = 'CTRL|SHIFT|ALT', action = act.MovePaneInStackRelative(-1) },
  { key = 'PageDown', mods = 'CTRL|SHIFT|ALT', action = act.MovePaneInStackRelative(1) },
  { key = 'p', mods = 'CTRL|ALT', action = act.ShowPaneNavigator },
}

return config
```

Change `key` and `mods` to add your preferred shortcuts. To remove an original
default shortcut, bind it to `act.DisableDefaultAssignment`. Settings > Keymap
overrides file bindings for the same key combination.

`ActivatePaneInStackRelative(offset)` accepts any signed offset. Zero and
offsets that return to the current pane have no effect.

## Move pane tabs with the keyboard

`MovePaneInStackRelative(offset)` moves the focused pane tab by a signed
offset within its stack. Movement stops at either end. Reordering keeps the
focused pane and zoom state. A one-pane stack and an offset of zero do nothing.
The default shortcuts are Ctrl+Shift+Alt+PageUp and Ctrl+Shift+Alt+PageDown.

Dragging a pane tab to another stack's bar still moves it into that stack;
drops onto a pane body still swap or split. Collapsed stacks and tmux-domain
panes cannot be dragged. A remote mux server must support same-stack pane moves
for keyboard reordering; older servers reject the request and keep the old order.

## Search pane names across tabs

`ShowPaneNavigator` opens a fuzzy search of every pane in the current window.
It includes hidden stack entries, panes outside the zoomed split, and custom
names set by renaming a pane tab. Each result includes its top-level tab name
and position to help distinguish matching names. Type to filter, use the arrow
keys to choose a result, and press Enter to focus it. Escape cancels.

Selecting a result switches to its tab and activates that pane in its stack.
A collapsed stack is restored. Zoom is preserved within the zoomed stack;
selecting a pane in another split exits zoom so the pane can be shown.
Search includes connected remote panes in this window. Other windows and
saved, disconnected sessions are outside its scope. Results are captured when
the picker opens; reopen it to refresh the list after panes are added or renamed.

For a customized picker, use:

```lua
act.ShowLauncherArgs {
  flags = 'FUZZY|PANES',
  title = 'Find a pane',
}
```

The `PANES` flag can be combined with existing launcher flags such as `TABS`.
`ActivatePaneById(id)` focuses a specific pane in the current window and is
the action the picker uses. Pane IDs belong to the running mux session and may
change after a restart.
