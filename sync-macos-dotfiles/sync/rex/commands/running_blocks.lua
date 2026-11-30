local blocks = require("lib.blocks")
local process = require("lib.process")

rex.action {
    name = "running_blocks",
    title = "Running Blocks…",
    description = "Pick a block that has a program running in it.",
    category = "Pane",
    keywords = "process activity running busy working command",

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
            local proc = blocks.call_method(entry.session_id, entry.block_id, "process")
            if process.is_running(proc) then
                items[#items + 1] = {
                    id = blocks.encode_id(entry.session_id, entry.block_id),
                    title = entry.title,
                    subtitle = entry.session_label .. " › " .. entry.window_label,
                    detail = process.command(proc),
                    icon = "terminal"
                }
            end
        end

        if #items == 0 then
            return {
                running = 0
            }
        end

        local chosen = rex.ui.pick {
            title = "Running Blocks",
            placeholder = "Filter running blocks",
            items = items
        }
        if not chosen then
            return
        end

        local session_id, block_id = blocks.decode_id(chosen)
        if not session_id or not block_id then
            return
        end

        local selected
        for _, entry in ipairs(entries) do
            if entry.session_id == session_id and entry.block_id == block_id then
                selected = entry
                break
            end
        end

        local focused, focus_err = rex.session.focus_block {
            session_id = session_id,
            block_id = block_id
        }
        if not focused then
            error(focus_err or "Could not focus the block", 0)
        end

        rex.client.queue("session.select", {
            session_id = session_id,
            window_id = selected and selected.window_id or nil
        })

        return {
            block_id = block_id,
            session_id = session_id
        }
    end
}

return "running_blocks"
