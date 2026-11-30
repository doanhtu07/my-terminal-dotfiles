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

local function tab_label(index)
    return "Tab " .. tostring(index)
end

local function window_label(window, index)
    if window.label and window.label ~= "" then
        return window.label
    end
    return tab_label(index)
end

local function block_label(block, window, index)
    if block.label and block.label ~= "" then
        return block.label
    end
    return window_label(window, index)
end

function M.list(ctx)
    local list, list_err = rex.call("session.list")
    if not list then
        return nil, list_err
    end

    local sessions = list.sessions or {}
    local current = ctx and ctx.session_id
    local entries = {}

    local function add_session(session)
        local view, view_err = rex.call("session.view", {
            session_id = session.session_id
        })
        if not view then
            return view_err
        end

        local windows = view.windows or {}
        for index, window in ipairs(windows) do
            local active = window.window_id == view.active_window_id
            local label = window_label(window, index)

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
                            title = block_label(block, window, index),
                            focused = active and window.focused_block_id == block.block_id or false,
                            active_window = active
                        }
                    end
                end
            end
        end

        return nil
    end

    if current then
        for _, session in ipairs(sessions) do
            if session.session_id == current then
                local err = add_session(session)
                if err then
                    return nil, err
                end
                break
            end
        end
    end

    for _, session in ipairs(sessions) do
        if session.session_id ~= current then
            local err = add_session(session)
            if err then
                return nil, err
            end
        end
    end

    return entries
end

return M
