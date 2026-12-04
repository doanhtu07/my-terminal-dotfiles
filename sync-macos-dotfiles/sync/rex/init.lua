-- Rex configuration. One action per commands/ module, shared helpers in lib/.
require("commands.new_tab_after")
require("commands.new_session_after")
require("commands.running_blocks")
require("commands.changed_blocks")
require("commands.open_in_vscode")
require("commands.copy_block_path")
require("commands.block_actions")

rex.bind("cmd+t", "new_tab_after")
rex.bind("cmd+n", "new_session_after")
rex.bind("alt+cmd+r", "running_blocks")
rex.bind("alt+cmd+g", "changed_blocks")
rex.bind("alt+cmd+o", "open_in_vscode")
rex.bind("alt+cmd+c", "copy_block_path")
rex.bind("alt+cmd+b", "block_actions")

-- OpenCode doesn't report a resume command yet. Detect the process and
-- continue the last session in the pane's project after a server restart.
-- Requires Rex 1.0.1 or newer (detect/run resume rules).
rex.set("resume.trust.opencode", {
  command = { "opencode" },
  flags = { ["--continue"] = "drop", ["-c"] = "drop" },
  run = { "opencode", "--continue" },
  detect = true,
})
