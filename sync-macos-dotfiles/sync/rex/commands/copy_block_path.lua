local cwd = require("lib.cwd")
local exec = require("lib.exec")

rex.action {
    name = "copy_block_path",
    title = "Copy Path",
    description = "Copy the block's working directory to the clipboard.",
    category = "Pane",
    keywords = "copy path cwd directory clipboard",
    args = {
        block_id = "string?",
        session_id = "string?"
    },

    run = function(ctx, args)
        args = args or {}
        local block_id = args.block_id or ctx.block_id
        local session_id = args.session_id or ctx.session_id

        local dir = cwd.for_block(block_id, session_id)
        if not dir then
            error("No working directory for this block", 0)
        end

        local copied, exec_err = exec.copy(dir)
        if not copied then
            error(exec_err or "Could not copy the path", 0)
        end

        return {
            path = dir
        }
    end
}

return "copy_block_path"
