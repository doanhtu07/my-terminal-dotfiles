local blocks = require("lib.blocks")

local M = {}

local function decode_pwd(pwd)
    if not pwd then
        return nil
    end
    if pwd:sub(1, 7) == "file://" then
        local rest = pwd:sub(8)
        local slash = rest:find("/")
        if slash then
            rest = rest:sub(slash)
        end
        pwd = rest
    end
    pwd = pwd:gsub("%%(%x%x)", function(h)
        return string.char(tonumber(h, 16))
    end)
    return pwd
end

M.decode_pwd = decode_pwd

function M.for_block(block_id, session_id)
    if not block_id then
        return nil
    end

    local pwd_result = blocks.call_method(session_id, block_id, "pwd")
    if pwd_result then
        local dir = decode_pwd(pwd_result.pwd)
        if dir and dir ~= "" then
            return dir
        end
    end

    local proc = blocks.call_method(session_id, block_id, "process")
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

return M
