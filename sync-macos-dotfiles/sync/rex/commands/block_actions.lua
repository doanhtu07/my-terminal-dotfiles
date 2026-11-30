local blocks = require("lib.blocks")
local process = require("lib.process")

local ACTIONS = {{
    id = "vscode",
    title = "Open in VS Code",
    icon = "code"
}, {
    id = "path",
    title = "Copy Block Path",
    icon = "document"
}, {
    id = "id",
    title = "Copy Block ID",
    icon = "terminal"
}}

rex.action {
    name = "block_actions",
    title = "Block Actions…",
    description = "Pick a block, then choose an action for it.",
    category = "Pane",
    keywords = "block tab vscode copy path id action",

    run = function(ctx)
        local entries, list_err = blocks.list(ctx)
        if not entries then
            error(list_err or "Could not list blocks", 0)
        end

        local items = {}
        for _, entry in ipairs(entries) do
            if #items >= 2000 then
                break
            end

            local detail
            if entry.focused then
                detail = "current"
            else
                local proc = blocks.call_method(entry.session_id, entry.block_id, "process")
                detail = process.basename(process.command(proc))
            end

            items[#items + 1] = {
                id = blocks.encode_id(entry.session_id, entry.block_id),
                title = entry.title,
                subtitle = entry.session_label .. " › " .. entry.window_label,
                detail = detail,
                icon = "terminal"
            }
        end

        local chosen = rex.ui.pick {
            title = "Block",
            placeholder = "Filter blocks",
            items = items
        }
        if not chosen then
            return
        end

        local session_id, block_id = blocks.decode_id(chosen)
        if not session_id or not block_id then
            return
        end

        local action = rex.ui.pick {
            title = "Action",
            items = ACTIONS
        }
        if not action then
            return
        end

        local target = {
            block_id = block_id,
            session_id = session_id
        }
        if action == "vscode" then
            return rex.invoke("open_in_vscode", target)
        elseif action == "path" then
            return rex.invoke("copy_block_path", target)
        elseif action == "id" then
            return rex.invoke("copy_block_id", target)
        end
    end
}

return "block_actions"
