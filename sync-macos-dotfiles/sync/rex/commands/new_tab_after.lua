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

        local created, create_err = rex.session.new_window {
            session_id = session_id,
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

        return {
            window_id = created.window_id
        }
    end
}

return "new_tab_after"
