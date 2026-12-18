local blocks = require("lib.blocks")
local header = require("lib.header")

local M = {}

-- Find the listed entry for the action's block or the one passed in args.
function M.target(ctx, args)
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

    for _, entry in ipairs(entries) do
        if entry.block_id == block_id and entry.session_id == session_id then
            return entry
        end
    end

    error("Block not found", 0)
end

-- Take the name from args, or ask with the current name already filled in.
function M.ask(raw, current, title, placeholder)
    local name = raw
    if not name then
        local answer, why, detail = rex.ui.input {
            title = title,
            placeholder = placeholder,
            value = current or "",
            confirm = "Rename"
        }
        if not answer then
            if why == "cancelled" then
                return nil
            end
            error(detail or ("Could not ask for the new name: " .. tostring(why)), 0)
        end
        name = answer
    end

    local stored, input_err = header.from_input(name)
    if not stored then
        error(input_err or "No name given", 0)
    end
    return stored
end

function M.set_tab(session_id, window_id, label)
    local renamed, rename_err = rex.call("session.set_window_label", {
        session_id = session_id,
        window_id = window_id,
        label = label
    })
    if not renamed then
        error(rename_err or "Could not rename the tab", 0)
    end
end

function M.set_pane(session_id, block_id, label)
    local labeled, label_err = rex.call("session.set_block_label", {
        session_id = session_id,
        block_id = block_id,
        label = label
    })
    if not labeled then
        error(label_err or "Could not rename the pane", 0)
    end
end

return M
