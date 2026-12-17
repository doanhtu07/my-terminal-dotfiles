-- Move the mouse to the center of a newly focused window.
-- Only moves when the cursor is outside the window, so clicking inside a
-- window leaves the cursor where you clicked.
local function pointInRect(point, rect)
    return point.x >= rect.x and point.x <= rect.x + rect.w and point.y >= rect.y and point.y <= rect.y + rect.h
end

local function centerWindowMouse(win)
    if not win or not win:isVisible() then
        return
    end

    local frame = win:frame()
    if frame.w <= 0 or frame.h <= 0 then
        return
    end

    local mouse = hs.mouse.absolutePosition()
    if pointInRect(mouse, frame) then
        return
    end

    hs.mouse.absolutePosition({
        x = frame.x + frame.w / 2,
        y = frame.y + frame.h / 2
    })
end

local filter = hs.window.filter.new()
filter:subscribe(hs.window.filter.windowFocused, function(win)
    local windowId = win:id()

    -- Let the window settle, then make sure focus has not moved on.
    hs.timer.doAfter(0.05, function()
        local focused = hs.window.focusedWindow()
        if focused and focused:id() == windowId then
            centerWindowMouse(focused)
        end
    end)
end)
