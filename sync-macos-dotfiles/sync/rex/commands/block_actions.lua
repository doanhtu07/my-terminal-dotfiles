local blocks = require("lib.blocks")
local cwd = require("lib.cwd")
local exec = require("lib.exec")

local ACTIONS = {{
    id = "vscode",
    title = "Open in VS Code"
}, {
    id = "path",
    title = "Copy Block Path"
}, {
    id = "id",
    title = "Copy Block ID"
}, {
    id = "block_name",
    title = "Copy Block Name"
}, {
    id = "tab_name",
    title = "Copy Tab Name"
}, {
    id = "session_name",
    title = "Copy Session Name"
}}

-- Resolve each picked block's directory once, so two tabs in the same folder
-- don't open VS Code twice or copy the same path twice.
local function unique_dirs(targets)
    local dirs, seen = {}, {}
    for _, target in ipairs(targets) do
        local dir = cwd.for_block(target.block_id, target.session_id)
        if dir and not seen[dir] then
            seen[dir] = true
            dirs[#dirs + 1] = dir
        end
    end
    return dirs
end

-- One copy per distinct name, in pick order: ticking three panes in one tab
-- should copy that tab's name once, not three times.
local function unique_names(targets, field)
    local names, seen = {}, {}
    for _, target in ipairs(targets) do
        local name = target[field]
        if name and name ~= "" and not seen[name] then
            seen[name] = true
            names[#names + 1] = name
        end
    end
    return names
end

local function copy_names(targets, field, what)
    local names = unique_names(targets, field)
    if #names == 0 then
        error("No " .. what .. " for the picked blocks", 0)
    end
    local copied, copy_err = exec.copy(table.concat(names, "\n"))
    if not copied then
        error(copy_err or ("Could not copy the " .. what), 0)
    end
    return {
        names = names
    }
end

-- The action ids double as the field that holds each name on a target.
local NAME_ACTIONS = {
    block_name = "block names",
    tab_name = "tab names",
    session_name = "session names"
}

local function apply(action, targets)
    if action == "vscode" then
        local dirs = unique_dirs(targets)
        if #dirs == 0 then
            error("No working directory for the picked blocks", 0)
        end
        for _, dir in ipairs(dirs) do
            local opened, exec_err = exec.open_in_vscode(dir)
            if not opened then
                error(exec_err or "Could not open VS Code", 0)
            end
        end
        return {
            paths = dirs
        }
    elseif action == "path" then
        local dirs = unique_dirs(targets)
        if #dirs == 0 then
            error("No working directory for the picked blocks", 0)
        end
        local copied, copy_err = exec.copy(table.concat(dirs, "\n"))
        if not copied then
            error(copy_err or "Could not copy the paths", 0)
        end
        return {
            paths = dirs
        }
    elseif action == "id" then
        -- Rex's pane.copy_id only copies the focused block. The picker can
        -- target any block, so copy the explicit IDs ourselves.
        local ids = {}
        for _, target in ipairs(targets) do
            ids[#ids + 1] = target.block_id
        end
        local copied, copy_err = exec.copy(table.concat(ids, "\n"))
        if not copied then
            error(copy_err or "Could not copy the block IDs", 0)
        end
        return {
            block_ids = ids
        }
    elseif action == "block_name" then
        return copy_names(targets, "block_name", NAME_ACTIONS.block_name)
    elseif action == "tab_name" then
        return copy_names(targets, "tab_name", NAME_ACTIONS.tab_name)
    elseif action == "session_name" then
        return copy_names(targets, "session_name", NAME_ACTIONS.session_name)
    end
end

rex.action {
    name = "block_actions",
    title = "Block Actions…",
    description = "Pick one or more blocks, then choose an action for them.",
    category = "Pane",
    keywords = "block tab session vscode copy path id name action multi select",

    run = function(ctx)
        local entries, list_err = blocks.list(ctx)
        if not entries then
            error(list_err or "Could not list blocks", 0)
        end

        local entry_by_id = {}
        for _, entry in ipairs(entries) do
            entry_by_id[blocks.encode_id(entry.session_id, entry.block_id)] = entry
        end

        -- Going back from the action list keeps the ticks the person made.
        local ticked = {}

        while true do
            local items, names = {}, {}
            for _, entry in ipairs(entries) do
                if #items >= 2000 then
                    break
                end

                local id = blocks.encode_id(entry.session_id, entry.block_id)
                local info = blocks.describe(entry.session_id, entry.block_id)
                local item = blocks.display(entry, info)
                item.id = id
                names[id] = blocks.name(entry, info)
                if ticked[id] then
                    item.selected = true
                end
                items[#items + 1] = item
            end

            local chosen, why = rex.ui.pick {
                title = "Block Actions",
                placeholder = "Search blocks…",
                confirm = "Continue",
                multiple = true,
                items = items
            }
            if not chosen then
                return
            end
            -- Confirming with nothing ticked returns an empty list.
            if #chosen == 0 then
                return
            end

            ticked = {}
            local targets = {}
            for _, id in ipairs(chosen) do
                ticked[id] = true
                local session_id, block_id = blocks.decode_id(id)
                if session_id and block_id then
                    local entry = entry_by_id[id]
                    targets[#targets + 1] = {
                        session_id = session_id,
                        block_id = block_id,
                        block_name = names[id],
                        tab_name = entry and entry.window_label,
                        session_name = entry and entry.session_label
                    }
                end
            end
            if #targets == 0 then
                return
            end

            local action, action_why = rex.ui.pick {
                title = "Action",
                items = ACTIONS
            }
            if action then
                return apply(action, targets)
            end

            -- Cancelling the action list goes back to the block list. Any other
            -- reason (timeout, no client) ends the action.
            if action_why ~= "cancelled" then
                return
            end
        end
    end
}

return "block_actions"
