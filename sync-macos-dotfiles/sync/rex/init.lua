-- Rex configuration. One action per commands/ module, shared helpers in lib/.
require("commands.new_tab_after")
require("commands.new_session_after")
require("commands.running_blocks")
require("commands.changed_header_blocks")
require("commands.open_in_vscode")
require("commands.copy_block_path")
require("commands.copy_block_name")
require("commands.copy_tab_name")
require("commands.copy_session_name")
require("commands.rename_tab_pane")
require("commands.rename_tab")
require("commands.rename_pane")
require("commands.block_actions")

rex.bind("cmd+t", "new_tab_after")
rex.bind("cmd+n", "new_session_after")
rex.bind("alt+cmd+o", "open_in_vscode")

-- OpenCode reports its on-screen session as `opencode --session <id>` when the
-- agent-tools program-resume TUI plugin is installed; Rex's built-in `opencode`
-- rule trusts that report. Keep a detection fallback for TUIs without the
-- reporter: continue the last session in the pane's project after a restart.
-- Requires Rex 1.0.1 or newer (detect/run resume rules).
rex.set("resume.trust.opencode-fallback", {
    command = {"opencode"},
    flags = {
        ["--continue"] = "drop",
        ["-c"] = "drop"
    },
    run = {"opencode", "--continue"},
    detect = true
})
