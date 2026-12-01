local M = {}

local function trim(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- How many paths `git status` reports in the working tree that holds `dir`.
-- Untracked files count, as they do in `git status`. A directory outside a Git
-- repository, or one that no longer exists, returns nil with the reason.
function M.change_count(dir)
    if not dir or dir == "" then
        return nil, "no directory"
    end

    local result, err = rex.exec({"git", "-C", dir, "status", "--porcelain=v1", "--untracked-files=normal"})
    if not result then
        return nil, err or "could not run git"
    end
    if not result.ok then
        return nil, trim(result.stderr or "git status failed")
    end

    local count = 0
    for _ in (result.stdout or ""):gmatch("[^\n]+") do
        count = count + 1
    end
    return count
end

return M
