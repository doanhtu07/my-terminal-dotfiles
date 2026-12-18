local blocks = require("lib.blocks")
local cwd = require("lib.cwd")
local git = require("lib.git")
local header = require("lib.header")

rex.action {
    name = "changed_header_blocks",
    title = "Changed Header Blocks…",
    description = "Pick a header block whose directory has uncommitted Git changes.",
    category = "Pane",
    keywords = "git status dirty changes modified staged untracked repository header # 📌",

    run = function(ctx)
        local entries, list_err = blocks.list(ctx)
        if not entries then
            error(list_err or "Could not list blocks", 0)
        end

        local items = {}
        -- Several tabs often share one directory. Check each directory once.
        local counts = {}

        for _, entry in ipairs(entries) do
            if #items >= 2000 then
                break
            end

            if header.is_header(entry.window_label) and header.is_header(entry.block_label) then
                local dir = cwd.for_block(entry.block_id, entry.session_id)
                if dir then
                    local count = counts[dir]
                    if count == nil then
                        count = git.change_count(dir)
                        counts[dir] = count or false
                    end

                    if count and count > 0 then
                        local info = blocks.describe(entry.session_id, entry.block_id)
                        local item = blocks.display(entry, info)
                        item.subtitle = item.subtitle .. " · " .. count .. (count == 1 and " change" or " changes")
                        item.id = blocks.encode_id(entry.session_id, entry.block_id)
                        items[#items + 1] = item
                    end
                end
            end
        end

        if #items == 0 then
            return {
                changed = 0
            }
        end

        local chosen = rex.ui.pick {
            title = "Changed Header Blocks",
            placeholder = "Filter header blocks with Git changes",
            items = items
        }
        if not chosen then
            return
        end

        local session_id, block_id = blocks.decode_id(chosen)
        if not session_id or not block_id then
            return
        end

        local selected
        for _, entry in ipairs(entries) do
            if entry.session_id == session_id and entry.block_id == block_id then
                selected = entry
                break
            end
        end

        local ok, select_err = blocks.select(selected)
        if not ok then
            error(select_err or "Could not focus the block", 0)
        end

        return {
            block_id = block_id,
            session_id = session_id
        }
    end
}

return "changed_header_blocks"
