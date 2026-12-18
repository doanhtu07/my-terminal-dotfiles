local rename = require("lib.rename")

rex.action {
    name = "rename_tab_pane",
    title = "Rename Tab and Pane…",
    description = "Rename the block's pane and its tab to the same name.",
    category = "Pane",
    keywords = "rename tab pane block label title",
    args = {
        label = "string?",
        block_id = "string?",
        session_id = "string?"
    },

    run = function(ctx, args)
        args = args or {}
        local entry = rename.target(ctx, args)
        local current, placeholder = rename.prompt(entry, "tab", "New tab and pane name")
        local name = rename.ask(args.label, current, "Rename Tab and Pane", placeholder)
        if not name then
            return
        end

        rename.set_pane(entry.session_id, entry.block_id, name)
        rename.set_tab(entry.session_id, entry.window_id, name)

        return {
            label = name,
            block_id = entry.block_id,
            window_id = entry.window_id
        }
    end
}

return "rename_tab_pane"
