local cwd = require("lib.cwd")

rex.action {
    name = "new_session_after",
    title = "New Session After Current",
    description = "Create a session next to the current session, in the same directory.",
    category = "Session",
    keywords = "new session workspace after beside adjacent next terminal",

    run = function(ctx)
        local session_id = ctx.session_id
        if not session_id then
            local current, err = rex.session.view {}
            if not current then
                error(err or "No current session", 0)
            end
            session_id = current.session_id
        end

        local listed, list_err = rex.call("session.list")
        if not listed then
            error(list_err or "Could not list sessions", 0)
        end

        -- The new session goes before whatever currently follows the current
        -- one. If the current session is last, the end is already next to it.
        local sessions = listed.sessions or {}
        local following
        for index, session in ipairs(sessions) do
            if session.session_id == session_id then
                following = sessions[index + 1]
                break
            end
        end

        local view, view_err = rex.session.view {
            session_id = session_id
        }
        if not view then
            error(view_err or "Could not read the session", 0)
        end

        local dir
        for _, window in ipairs(view.windows or {}) do
            if window.window_id == view.active_window_id and window.focused_block_id then
                dir = cwd.for_block(window.focused_block_id, session_id)
                break
            end
        end

        local created, create_err = rex.call("session.create", {
            initial_windows = {{
                layout = rex.layout.block {
                    flavor = "com.superlogical.terminal.shell",
                    options = {
                        cwd = dir
                    }
                }
            }}
        })
        if not created then
            error(create_err or "Could not create the session", 0)
        end

        local created_session_id = created.session_id
        local first_window = created.initial_windows and created.initial_windows[1]

        -- A newly created session's blocks have no owner yet, and session.move
        -- needs this connection attached to the session it moves.
        local attached, attach_err = rex.call("session.attach", {
            session_id = created_session_id
        })
        if not attached then
            error(attach_err or "Could not attach to the new session", 0)
        end

        local owned, own_err = rex.call("session.own_block", {
            session_id = created_session_id,
            block_ids = first_window and first_window.block_ids or nil
        })
        if not owned then
            error(own_err or "Could not own the new session's block", 0)
        end

        if following then
            local moved, move_err = rex.call("session.move", {
                session_id = created_session_id,
                before_session_id = following.session_id
            })
            if not moved then
                error(move_err or "Could not move the new session", 0)
            end
        end

        -- Give the app a moment to apply the new session before asking it to
        -- show it, as "New Tab After Current" does for a new window.
        rex.exec({"sleep", "0.2"})
        rex.client.queue("session.select", {
            session_id = created_session_id,
            window_id = first_window and first_window.window_id or nil
        })

        return {
            session_id = created_session_id,
            window_id = first_window and first_window.window_id or nil
        }
    end
}

return "new_session_after"
