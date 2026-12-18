local rename = require("lib.rename")

rex.action {
    name = "rename_tab",
    title = "Rename Tab…",
    description = "Rename the block's tab, starting from its current name.",
    category = "Tab",
    keywords = "rename tab window name title label current prefill",
    args = {
        label = "string?",
        block_id = "string?",
        session_id = "string?"
    },

    run = function(ctx, args)
        args = args or {}
        local entry = rename.target(ctx, args)
        local current, placeholder = rename.prompt(entry, "tab", "New tab name")
        local name = rename.ask(args.label, current, "Rename Tab", placeholder)
        if not name then
            return
        end

        rename.set_tab(entry.session_id, entry.window_id, name)
        return {
            label = name,
            window_id = entry.window_id
        }
    end
}

return "rename_tab"
