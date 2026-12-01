local cwd = require("lib.cwd")

rex.action {
    name = "new_tab_after",
    title = "New Tab After Current",
    description = "Open a terminal tab after the current tab, in the same directory.",
    category = "Tab",
    keywords = "new tab window after beside adjacent terminal",

    run = function(ctx)
        local session_id = ctx.session_id
        if not session_id then
            local current, err = rex.session.view {}
            if not current then
                error(err or "No current session", 0)
            end
            session_id = current.session_id
        end

        local view, view_err = rex.session.view {
            session_id = session_id
        }
        if not view then
            error(view_err or "Could not read the session", 0)
        end

        local windows = view.windows or {}
        local active, following
        for index, window in ipairs(windows) do
            if window.window_id == view.active_window_id then
                active = window
                following = windows[index + 1]
                break
            end
        end

        local dir
        if active and active.focused_block_id then
            dir = cwd.for_block(active.focused_block_id, session_id)
        end

        -- Create the tab without taking focus, then move it into place, then
        -- focus it. Creating it focused makes the later focus step a no-op,
        -- because the session's active window is already the new tab: the
        -- server then sends no active_window_changed event after the move, and
        -- the app keeps showing the tab it had before.
        local created, create_err = rex.session.new_window {
            session_id = session_id,
            focus = false,
            layout = rex.layout.block {
                flavor = "com.superlogical.terminal.shell",
                options = {
                    cwd = dir
                }
            }
        }
        if not created then
            error(create_err or "Could not create the tab", 0)
        end

        -- A tab created at the end needs no move; otherwise place it before the tab
        -- that currently follows the active one.
        if following then
            local moved, move_err = rex.session.move_window {
                session_id = session_id,
                window_id = created.window_id,
                before_window_id = following.window_id
            }
            if not moved then
                error(move_err or "Could not move the tab", 0)
            end
        end

        -- Focus last, after the move, so the session's active window really
        -- changes here and the server emits active_window_changed.
        local focused, focus_err = rex.session.focus_window {
            session_id = session_id,
            window_id = created.window_id
        }
        if not focused then
            error(focus_err or "Could not focus the new tab", 0)
        end

        -- The app keeps its own selected tab, so the server-side focus above
        -- doesn't change what it shows. Ask the app that ran the action to show
        -- the new tab. A CLI run has no app to ask, and the app refuses client
        -- actions that come from one.
        local clients = ctx.client_id and rex.session.list_clients {
            session_id = session_id
        }
        for _, client in ipairs(clients and clients.clients or {}) do
            if client.client_id == ctx.client_id and client.info and client.info.kind == "app" then
                -- The app drops the request when it arrives before the app has
                -- applied the new window, so give it a moment first.
                rex.exec({"sleep", "0.2"})
                rex.client.queue("session.select", {
                    session_id = session_id,
                    window_id = created.window_id
                })
                break
            end
        end

        return {
            window_id = created.window_id
        }
    end
}

return "new_tab_after"
