local process = require("lib.process")

local M = {}

local TERMINAL = "com.superlogical.terminal"

function M.call_method(session_id, block_id, method)
    if session_id then
        return rex.call("block.method", {
            session_id = session_id,
            block_id = block_id,
            method = method
        })
    end
    return rex.block.call(TERMINAL, method, {
        block_id = block_id
    })
end

function M.encode_id(session_id, block_id)
    return session_id .. "\t" .. block_id
end

function M.decode_id(id)
    if not id then
        return nil
    end
    local session_id, block_id = id:match("^([^\t]+)\t(.+)$")
    return session_id, block_id
end

local function trim(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- The title a program set for its terminal, trimmed, or an empty string.
function M.title(session_id, block_id)
    local result = M.call_method(session_id, block_id, "title")
    return trim(result and result.title or "")
end

-- The name Rex's own Go to Anything shows: the terminal's title when a program
-- set one, otherwise the tab's label. `command` is the non-shell program in the
-- foreground, so the picker can be searched by agent name.
function M.describe(session_id, block_id, proc)
    local title = M.title(session_id, block_id)

    proc = proc or M.call_method(session_id, block_id, "process")
    local command = process.command(proc)
    if command then
        command = command:gsub("^%-", "")
        if process.is_shell_name(command) then
            command = nil
        end
    end

    return {
        title = title,
        command = command
    }
end

-- The name people see for a block.
-- A program's terminal title is the most specific name. Without one, use the
-- block's own label rather than the tab's, because a tab can hold several
-- panes: a pane labeled "--build" in a tab labeled "mobile" is not the pane
-- labeled "mobile". The default "shell" label names nothing, so fall back to
-- the tab's label for those.
function M.name(entry, info)
    local title = info and info.title
    if not title or title == "" then
        title = entry.block_label
        if not title or title == "" or title == "shell" then
            title = entry.window_label
        end
    end
    return title
end

-- The three names a block has: its own, its tab's, and its session's, named
-- the way the picker names it. The labels only exist in a listing, so look the
-- block up there. Nil and a reason when it is not a placed terminal.
function M.names(ctx, session_id, block_id)
    local entries, list_err = M.list(ctx)
    if not entries then
        return nil, list_err
    end

    for _, entry in ipairs(entries) do
        if entry.block_id == block_id and (not session_id or entry.session_id == session_id) then
            return {
                block = M.name(entry, M.describe(entry.session_id, entry.block_id)),
                tab = entry.window_label,
                session = entry.session_label
            }
        end
    end

    return nil, "Block not found"
end

-- Two lines: the block's name, then what it is. The session is on every row so
-- filtering by session name finds every block in it; the program is the "tag"
-- line, keeping the name line clean.
function M.display(entry, info)
    local title = M.name(entry, info)

    local subtitle = entry.session_label
    if entry.window_label and entry.window_label ~= "" and entry.window_label ~= title then
        subtitle = subtitle .. " · " .. entry.window_label
    end
    if info and info.command then
        subtitle = subtitle .. " · " .. info.command
    end

    return {
        title = title,
        subtitle = subtitle
    }
end

-- Focus a block and bring its session and tab forward, the way the pickers do.
function M.select(entry)
    if not entry then
        return nil, "No block to select"
    end

    local focused, focus_err = rex.session.focus_block {
        session_id = entry.session_id,
        block_id = entry.block_id
    }
    if not focused then
        return nil, focus_err or "Could not focus the block"
    end

    rex.client.queue("session.select", {
        session_id = entry.session_id,
        window_id = entry.window_id
    })
    return true
end

-- Every placed terminal block, in the server's session order, then tab order.
function M.list(ctx)
    -- Attach to every session's events so session.view works for sessions
    -- other than the action's own. Without this the server rejects them with
    -- "stream is not attached to session" and they are silently skipped.
    local all, list_err = rex.call("session.attach_all", {
        event_scope = "session"
    })
    if not all then
        return nil, list_err
    end

    local sessions = all.sessions or {}
    local current = ctx and ctx.session_id
    local entries = {}

    for _, session in ipairs(sessions) do
        local view, view_err = rex.call("session.view", {
            session_id = session.session_id
        })
        if not view then
            -- A session the action's client isn't attached to is skipped; the
            -- current session failing is fatal.
            if current and session.session_id == current then
                return nil, view_err
            end
            rex.log("warn", "rex blocks: skipped session " .. tostring(session.label) .. ": " .. tostring(view_err))
        else
            for index, window in ipairs(view.windows or {}) do
                local label = window.label
                if not label or label == "" then
                    label = "Tab " .. tostring(index)
                end
                local active = window.window_id == view.active_window_id

                for _, layer in ipairs(window.layers or {}) do
                    for _, block in ipairs(layer.blocks or {}) do
                        if block.creator_name == TERMINAL then
                            entries[#entries + 1] = {
                                session_id = session.session_id,
                                session_label = view.label or session.label or session.session_id,
                                window_id = window.window_id,
                                window_label = label,
                                window_index = index,
                                block_id = block.block_id,
                                block_label = block.label,
                                focused = active and window.focused_block_id == block.block_id or false
                            }
                        end
                    end
                end
            end
        end
    end

    return entries
end

return M
