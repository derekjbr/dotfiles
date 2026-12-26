hl.config({
    input = {
        kb_layout = "us",

        follow_mouse = 1,
        sensitivity = 0,

        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            disable_while_typing = true,
            tap_and_drag = true,
            scroll_factor = 1.0,
        },
    },
})

-- Three-finger workspace navigation
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

-- =========================================
-- WEZTERM FONT ZOOM WITH TRACKPAD PINCH
-- =========================================

local pinchScale = 1.0

hl.gesture({
    fingers = 2,
    direction = "pinch",

    action = {
        start = function(e)
            pinchScale = 1.0
        end,

        update = function(e)
            pinchScale = e.scale
        end,

        finish = function(e)
            local window = hl.get_active_window()

            if not window or window.class ~= "org.wezfurlong.wezterm" then
                return
            end

            if pinchScale < 0.90 then
                hl.dispatch(hl.dsp.send_shortcut({
                    mods = "CTRL",
                    key = "minus",
                }))
            elseif pinchScale > 1.10 then
                hl.dispatch(hl.dsp.send_shortcut({
                    mods = "CTRL",
                    key = "equal",
                }))
            end
        end,
    },
})
