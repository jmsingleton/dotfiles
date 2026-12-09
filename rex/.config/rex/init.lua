-- Migrated from ~/.tmux.conf (prefix ctrl+b)
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>r", "client.config.reload")

-- Let programs that use ctrl+b themselves still receive it
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Session picker (lists sessions on every connected host). Jumping straight to
-- a remote host's session isn't possible yet: the app only selects sessions on
-- the host it is showing, and Switch Host takes no arguments.
rex.bind("ctrl+b>s", "session.switch")
