local M = {}

local function last_error_line(result, fallback)
    if result and result.stderr and result.stderr ~= "" then
        local line = result.stderr:gsub("%s+$", ""):match("([^\n]+)$")
        if line and line ~= "" then
            return line
        end
    end
    return fallback
end

function M.copy(text)
    local result, err = rex.exec({"pbcopy"}, {
        stdin = text
    })
    if not result then
        return nil, err or "pbcopy failed"
    end
    if not result.ok then
        return nil, last_error_line(result, "pbcopy exited with status " .. tostring(result.code))
    end
    return true
end

function M.open_in_vscode(dir)
    local attempts = {{"code", "-n", dir},
                      {"/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code", "-n", dir},
                      {"open", "-n", "-a", "Visual Studio Code", dir}}

    local last
    for _, argv in ipairs(attempts) do
        local result, err = rex.exec(argv)
        if not result then
            last = err
        elseif result.ok then
            return true
        else
            last = last_error_line(result, "VS Code exited with status " .. tostring(result.code))
        end
    end

    return nil, last or "could not launch VS Code"
end

return M
