local rename = require("lib.rename")

rex.action {
    name = "rename_pane",
    title = "Rename Pane…",
    description = "Rename the block's pane, starting from its current name.",
    category = "Pane",
    keywords = "rename pane block name title label current prefill",
    args = {
        label = "string?",
        block_id = "string?",
        session_id = "string?"
    },

    run = function(ctx, args)
        args = args or {}
        local entry = rename.target(ctx, args)
        local current, placeholder = rename.prompt(entry, "pane", "New pane name")
        local name = rename.ask(args.label, current, "Rename Pane", placeholder)
        if not name then
            return
        end

        rename.set_pane(entry.session_id, entry.block_id, name)
        return {
            label = name,
            block_id = entry.block_id
        }
    end
}

return "rename_pane"
