local M = {}

M.PREFIX = "📌 "

local function trim(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function as_header(text)
    if text:sub(1, #M.PREFIX) == M.PREFIX then
        text = trim(text:sub(#M.PREFIX + 1))
    end
    text = trim((text:gsub("^#+%s*", "")))
    if text == "" then
        return nil
    end
    return M.PREFIX .. "#" .. text
end

function M.is_header(label)
    return
        type(label) == "string" and label:sub(1, #M.PREFIX) == M.PREFIX and label:sub(#M.PREFIX + 1, #M.PREFIX + 1) ==
            "#"
end

-- Turn what the person typed into the label we store: #name marks a header
-- and gets the padding prefix, while --name and plain names stay normal.
function M.from_input(raw)
    if type(raw) ~= "string" then
        return nil, "No name given"
    end

    local text = trim(raw)
    if text == "" then
        return nil, "No name given"
    end

    if text:sub(1, #M.PREFIX) == M.PREFIX or text:sub(1, 1) == "#" then
        local label = as_header(text)
        if not label then
            return nil, "No name given after #"
        end
        return label
    end

    if text:sub(1, 2) == "--" then
        local name = trim(text:sub(3))
        if name == "" then
            return nil, "No name given after --"
        end
        return name
    end

    return text
end

-- Convert an already-saved header label to the 📌 #name form.
function M.migrate(label)
    if type(label) ~= "string" then
        return label
    end

    local text = trim(label)
    local pinned = text:sub(1, #M.PREFIX) == M.PREFIX
    if not pinned and text:sub(1, 1) ~= "#" then
        return label
    end

    local header = as_header(text)
    if not header then
        return label
    end
    return header
end

return M
