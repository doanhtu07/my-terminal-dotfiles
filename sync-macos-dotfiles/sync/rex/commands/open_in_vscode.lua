local cwd = require("lib.cwd")
local exec = require("lib.exec")

rex.action{
  name = "open_in_vscode",
  title = "Open in VS Code",
  description = "Open the block's working directory in Visual Studio Code.",
  category = "Pane",
  keywords = "code editor open folder directory cwd",
  args = { block_id = "string?", session_id = "string?" },

  run = function(ctx, args)
    args = args or {}
    local block_id = args.block_id or ctx.block_id
    local session_id = args.session_id or ctx.session_id

    local dir = cwd.for_block(block_id, session_id)
    if not dir then error("No working directory for this block", 0) end

    local opened, exec_err = exec.open_in_vscode(dir)
    if not opened then error(exec_err or "Could not open VS Code", 0) end

    return { path = dir }
  end,
}

return "open_in_vscode"
