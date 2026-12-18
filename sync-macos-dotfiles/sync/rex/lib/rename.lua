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

local function default_window_label(window_id)
    if type(window_id) ~= "string" then
        return nil
    end

    local suffix = window_id:match("([^-]+)$")
    if not suffix or #suffix < 8 then
        return nil
    end

    return "Window " .. suffix:sub(-8)
end

local function is_generated_label(entry, kind)
    if kind == "tab" then
        return entry.window_label == default_window_label(entry.window_id)
    end

    return entry.block_label == "shell"
end

-- The dialog's starting value and placeholder. A generated label ("Window
-- <suffix>" for a tab, "shell" for a pane) is not a name, so start from the
-- terminal's title instead, the way Rex's own rename dialog names it. A custom
-- label is prefilled as the value. In both cases the name is the input's
-- default value, not just its placeholder.
function M.prompt(entry, kind, placeholder)
    local label = kind == "tab" and entry.window_label or entry.block_label
    if label and label ~= "" and not is_generated_label(entry, kind) then
        return label, placeholder
    end

    local title = blocks.describe(entry.session_id, entry.block_id).title
    if title and title ~= "" then
        return title, placeholder
    end

    return "", placeholder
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
