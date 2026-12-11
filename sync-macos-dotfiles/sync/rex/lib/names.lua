local blocks = require("lib.blocks")
local exec = require("lib.exec")

local M = {}

local WHAT = {
    block = "block name",
    tab = "tab name",
    session = "session name"
}

-- Copy the block's own name, its tab's, or its session's. Standalone actions
-- pass the field, so each keeps its own title in the command palette.
function M.copy(kind, ctx, args)
    args = args or {}
    local block_id = args.block_id or ctx.block_id
    local session_id = args.session_id or ctx.session_id
    local what = WHAT[kind] or kind

    local names, find_err = blocks.names(ctx, session_id, block_id)
    if not names then
        error(find_err or "Could not find the block", 0)
    end

    local value = names[kind]
    if not value or value == "" then
        error("No " .. what .. " for this block", 0)
    end

    local copied, copy_err = exec.copy(value)
    if not copied then
        error(copy_err or ("Could not copy the " .. what), 0)
    end

    return {
        name = value
    }
end

return M
