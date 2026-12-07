local M = {}

local SHELLS = {
    zsh = true,
    bash = true,
    sh = true,
    fish = true,
    nu = true,
    tcsh = true,
    csh = true,
    ksh = true,
    dash = true,
    elvish = true,
    xonsh = true,
    pwsh = true,
    powershell = true,
    -- macOS starts a login shell under /usr/bin/login. When that shell is
    -- stopped, login is the foreground process; it is not a running program.
    login = true
}

-- Login shells carry a leading dash in argv0, such as "-zsh".
local function normalized(name)
    if not name then
        return nil
    end
    name = name:gsub("^%-", "")
    return name:lower()
end

function M.is_shell(proc)
    if not proc then
        return false
    end
    local by_argv0 = normalized(proc.argv0)
    local by_name = normalized(proc.name)
    return (by_argv0 and SHELLS[by_argv0] or by_name and SHELLS[by_name]) or false
end

-- A block opened with a command runs that command as the terminal's own
-- child, so foreground and child share a pid while it works. Only a shell in
-- the foreground means nothing is running.
function M.is_running(proc)
    if not proc or not proc.foreground then
        return false
    end
    return not M.is_shell(proc.foreground)
end

function M.basename(path)
    if not path then
        return nil
    end
    local name = path:match("([^/]+)$")
    if name and name ~= "" then
        return name
    end
    return path
end

function M.cwd(proc)
    if not proc then
        return nil
    end
    if proc.foreground and proc.foreground.cwd and proc.foreground.cwd ~= "" then
        return proc.foreground.cwd
    end
    if proc.child and proc.child.cwd and proc.child.cwd ~= "" then
        return proc.child.cwd
    end
    if proc.home and proc.home ~= "" then
        return proc.home
    end
    return nil
end

function M.is_shell_name(name)
    local normalized_name = normalized(name)
    return normalized_name ~= nil and SHELLS[normalized_name] or false
end

function M.command(proc)
    if not proc or not proc.foreground then
        return nil
    end
    local foreground = proc.foreground
    if foreground.script then
        local name = M.basename(foreground.script)
        if name and name ~= "" then
            return name
        end
    end
    return foreground.argv0 or foreground.name
end

return M
