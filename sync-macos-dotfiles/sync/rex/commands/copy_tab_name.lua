local names = require("lib.names")

rex.action {
    name = "copy_tab_name",
    title = "Copy Tab Name",
    description = "Copy the name of the block's tab to the clipboard.",
    category = "Pane",
    keywords = "copy name tab window pane clipboard",
    args = {
        block_id = "string?",
        session_id = "string?"
    },

    run = function(ctx, args)
        return names.copy("tab", ctx, args)
    end
}

return "copy_tab_name"
