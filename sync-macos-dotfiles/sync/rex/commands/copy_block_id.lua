local exec = require("lib.exec")

rex.action {
    name = "copy_block_id",
    title = "Copy Block ID",
    description = "Copy the selected block's ID to the clipboard.",
    category = "Pane",
    keywords = "copy block id clipboard",
    args = {
        block_id = "string?",
        session_id = "string?"
    },

    run = function(ctx, args)
        args = args or {}
        local block_id = args.block_id or ctx.block_id
        if not block_id then
            error("No block selected", 0)
        end

        local copied, exec_err = exec.copy(block_id)
        if not copied then
            error(exec_err or "Could not copy the block ID", 0)
        end

        return {
            block_id = block_id
        }
    end
}

return "copy_block_id"
