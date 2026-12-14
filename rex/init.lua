-- Rex config, migrated from iTerm2 (com.googlecode.iterm2.plist).
-- Herdr and Ghostty: nothing to bind (every line was a setting with no Rex counterpart).
-- cmd+k stays on Rex's session picker.

-- iTerm2 GlobalKeyMap
rex.bind("shift+cmd+left", "client.tab.move", { direction = "backward" }) -- 0xf702-0x320000, action 33
rex.bind("shift+cmd+right", "client.tab.move", { direction = "forward" }) -- 0xf703-0x320000, action 34

-- iTerm2 profile "Default" Keyboard Map (profile "teste-browser" is identical)
rex.bind("ctrl+2", "pane.send_key", { key = "ctrl+space" }) -- 0x32-0x40000, hex 0x00
rex.bind("ctrl+3", "pane.send_key", { key = "esc" }) -- 0x33-0x40000, hex 0x1b
rex.bind("ctrl+4", "pane.send_key", { key = "ctrl+\\" }) -- 0x34-0x40000, hex 0x1c
rex.bind("ctrl+5", "pane.send_key", { key = "ctrl+]" }) -- 0x35-0x40000, hex 0x1d
rex.bind("ctrl+6", "pane.send_key", { key = "ctrl+shift+6" }) -- 0x36-0x40000, hex 0x1e
rex.bind("ctrl+7", "pane.send_key", { key = "ctrl+shift+-" }) -- 0x37-0x40000, hex 0x1f
rex.bind("ctrl+8", "pane.send_key", { key = "backspace" }) -- 0x38-0x40000, hex 0x7f
rex.bind("ctrl+-", "pane.send_key", { key = "ctrl+shift+-" }) -- 0x2d-0x40000, hex 0x1f
rex.bind("delete", "pane.send_key", { key = "ctrl+d" }) -- 0xf728-0x0, hex 0x4
rex.bind("cmd+left", "pane.send_key", { key = "ctrl+a" }) -- 0xf702-0x300000, hex 0x1
rex.bind("cmd+right", "pane.send_key", { key = "ctrl+e" }) -- 0xf703-0x300000, hex 0x5
rex.bind("cmd+backspace", "pane.send_key", { key = "ctrl+u" }) -- 0x7f-0x100000, hex 0x15
