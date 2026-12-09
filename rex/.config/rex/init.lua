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

-- Homelab actions (command palette, category "Homelab")
local function open(name, title, url)
  rex.action{ name = name, title = title, category = "Homelab", run = function()
    rex.exec({ "/usr/bin/open", url })
  end }
end
open("homelab_open_langfuse", "Open Langfuse", "http://localhost:3000")
open("homelab_open_kuma", "Open Uptime Kuma", "http://192.168.1.25:3001")
open("homelab_open_grafana", "Open Grafana", "http://192.168.1.25:3000")

rex.action{
  name = "homelab_restore_panes", title = "Restore Server Panes", category = "Homelab",
  description = "Restart programs in mediaserver and moonbloom panes left idle after a reboot",
  run = function()
    local jobs = {}
    for _, host in ipairs({ "mediaserver", "moonbloom" }) do
      jobs[host] = rex.exec.start({ "/usr/bin/ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=8",
        host, ".local/bin/rex-restore" }, { timeout = 25 })
    end
    local out = {}
    for host, h in pairs(jobs) do
      local r = h:wait(26)
      out[host] = (r and r.ok) and r.stdout or ("failed: " .. tostring(r and (r.stderr ~= "" and r.stderr or r.code)))
    end
    return out
  end,
}

rex.action{
  name = "homelab_restart_tunnel", title = "Restart Langfuse Tunnel", category = "Homelab",
  run = function()
    local uid = rex.exec({ "/usr/bin/id", "-u" }).stdout:gsub("%s+", "")
    return rex.exec({ "/bin/launchctl", "kickstart", "-k", "gui/" .. uid .. "/local.rex-tunnel-langfuse" }).ok
  end,
}
