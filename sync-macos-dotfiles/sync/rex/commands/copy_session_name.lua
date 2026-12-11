local names = require("lib.names")

rex.action {
    name = "copy_session_name",
    title = "Copy Session Name",
    description = "Copy the name of the block's session to the clipboard.",
    category = "Pane",
    keywords = "copy name session workspace pane clipboard",
    args = {
        block_id = "string?",
        session_id = "string?"
    },

    run = function(ctx, args)
        return names.copy("session", ctx, args)
    end
}

return "copy_session_name"
