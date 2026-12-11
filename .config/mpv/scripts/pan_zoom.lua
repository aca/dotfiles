-- drag-to-pan and cursor-centric zoom
local drag = nil

local function video_size()
    local d = mp.get_property_native("osd-dimensions")
    return d, d.w - d.ml - d.mr, d.h - d.mt - d.mb
end

local function on_mouse_move(_, pos)
    if not drag or not pos then return end
    local _, vw, vh = video_size()
    if vw <= 0 or vh <= 0 then return end
    mp.set_property_number("video-pan-x", drag.px + (pos.x - drag.x) / vw)
    mp.set_property_number("video-pan-y", drag.py + (pos.y - drag.y) / vh)
end

mp.add_key_binding(nil, "drag", function(e)
    if e.event == "down" then
        local x, y = mp.get_mouse_pos()
        drag = {
            x = x, y = y,
            px = mp.get_property_number("video-pan-x"),
            py = mp.get_property_number("video-pan-y"),
        }
        mp.observe_property("mouse-pos", "native", on_mouse_move)
    elseif e.event == "up" then
        drag = nil
        mp.unobserve_property(on_mouse_move)
    end
end, { complex = true })

-- keep the video point under the cursor fixed while zooming
mp.register_script_message("zoom", function(step)
    step = tonumber(step)
    local d, vw, vh = video_size()
    if vw <= 0 or vh <= 0 then return end
    local x, y = mp.get_mouse_pos()
    local ux = (x - d.ml) / vw - 0.5
    local uy = (y - d.mt) / vh - 0.5
    local s = 2 ^ step
    mp.set_property_number("video-zoom", mp.get_property_number("video-zoom") + step)
    mp.set_property_number("video-pan-x", (mp.get_property_number("video-pan-x") + ux) / s - ux)
    mp.set_property_number("video-pan-y", (mp.get_property_number("video-pan-y") + uy) / s - uy)
end)
