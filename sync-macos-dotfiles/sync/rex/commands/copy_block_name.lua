local names = require("lib.names")

rex.action {
    name = "copy_block_name",
    title = "Copy Block Name",
    description = "Copy the block's name to the clipboard.",
    category = "Pane",
    keywords = "copy name block pane title clipboard",
    args = {
        block_id = "string?",
        session_id = "string?"
    },

    run = function(ctx, args)
        return names.copy("block", ctx, args)
    end
}

return "copy_block_name"
