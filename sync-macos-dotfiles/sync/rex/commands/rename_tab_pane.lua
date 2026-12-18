local blocks = require("lib.blocks")
local header = require("lib.header")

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
        local block_id = args.block_id or ctx.block_id
        local session_id = args.session_id or ctx.session_id
        if not block_id or not session_id then
            error("No block for this action", 0)
        end

        local entries, list_err = blocks.list(ctx)
        if not entries then
            error(list_err or "Could not list blocks", 0)
        end

        local entry
        for _, candidate in ipairs(entries) do
            if candidate.block_id == block_id and candidate.session_id == session_id then
                entry = candidate
                break
            end
        end
        if not entry then
            error("Block not found", 0)
        end

        local name = args.label
        if not name then
            local answer, why, detail = rex.ui.input {
                title = "Rename Tab and Pane",
                placeholder = "New tab and pane name",
                value = entry.window_label or "",
                confirm = "Rename"
            }
            if not answer then
                if why == "cancelled" then
                    return
                end
                error(detail or ("Could not ask for the new name: " .. tostring(why)), 0)
            end
            name = answer
        end

        local stored, input_err = header.from_input(name)
        if not stored then
            error(input_err or "No name given", 0)
        end
        name = stored

        local labeled, label_err = rex.call("session.set_block_label", {
            session_id = session_id,
            block_id = block_id,
            label = name
        })
        if not labeled then
            error(label_err or "Could not rename the pane", 0)
        end

        local renamed, rename_err = rex.call("session.set_window_label", {
            session_id = session_id,
            window_id = entry.window_id,
            label = name
        })
        if not renamed then
            error(rename_err or "Could not rename the tab", 0)
        end

        return {
            label = name,
            block_id = block_id,
            window_id = entry.window_id
        }
    end
}

return "rename_tab_pane"
