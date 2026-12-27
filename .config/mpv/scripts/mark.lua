-- EDL bookmark script
-- Press 'm' to mark start, 'm' again to mark end, then ENTER to append
-- the range to ~/store/video/mark.edl (ESC cancels).

local utils = require 'mp.utils'
local msg = require 'mp.msg'

local start_time = nil
local end_time = nil

local overlay = mp.create_osd_overlay("ass-events")
local hide_timer = nil

local function osd(text, duration)
    duration = duration or 3
    overlay.data = "{\\an8}" .. text:gsub("\n", "\\N")
    overlay:update()
    if hide_timer then hide_timer:kill() end
    hide_timer = mp.add_timeout(duration, function() overlay:remove() end)
end

local function fmt_time(t)
    local h = math.floor(t / 3600)
    local m = math.floor((t % 3600) / 60)
    local s = t % 60
    return string.format("%02d:%02d:%06.3f", h, m, s)
end

local function reset()
    start_time = nil
    end_time = nil
    mp.remove_key_binding("mark-confirm")
    mp.remove_key_binding("mark-cancel")
end

local function do_save()
    local path = mp.get_property("path")
    if not path then
        osd("mark: no file")
        reset()
        return
    end
    if not path:match("^%a[%w+%-.]*://") then
        path = utils.join_path(mp.get_property("working-directory"), path)
    end

    local dir = utils.join_path(os.getenv("HOME"), "store/video")
    os.execute("mkdir -p " .. string.format("%q", dir))
    local file = utils.join_path(dir, "mark.edl")

    local f = io.open(file, "r")
    local need_header = (f == nil)
    if f then f:close() end

    local err
    f, err = io.open(file, "a")
    if not f then
        msg.error("mark failed: " .. tostring(err))
        osd("mark failed: " .. tostring(err), 5)
        reset()
        return
    end
    if need_header then f:write("# mpv EDL v0\n") end
    -- %len% prefix lets paths contain commas
    f:write(string.format("%%%d%%%s,%.3f,%.3f\n", #path, path, start_time, end_time - start_time))
    f:close()

    msg.info(string.format("mark: %s %s -> %s", path, fmt_time(start_time), fmt_time(end_time)))
    osd(string.format("mark saved (%.2fs) -> %s", end_time - start_time, file), 5)
    reset()
end

local function mark()
    local t = mp.get_property_number("time-pos")
    if not t then return end
    if start_time == nil then
        start_time = t
        osd("mark start: " .. fmt_time(t))
    else
        if t <= start_time then
            osd("end must be after start; resetting start")
            start_time = t
            return
        end
        end_time = t
        osd(string.format(
            "mark %s -> %s (%.2fs)\n[enter] save  [esc] cancel",
            fmt_time(start_time), fmt_time(end_time), end_time - start_time), 10)
        mp.add_forced_key_binding("ENTER", "mark-confirm", do_save)
        mp.add_forced_key_binding("ESC", "mark-cancel", function()
            osd("mark cancelled")
            reset()
        end)
    end
end

mp.add_key_binding("m", "mark-set", mark)
