-- =========================================
-- WINDOW KEYBINDINGS
-- =========================================

local mainMod = "SUPER"

-- Close focused window
hl.bind(
    mainMod .. " + X",
    hl.dsp.window.close()
)

-- Toggle floating
hl.bind(
    mainMod .. " + V",
    hl.dsp.window.float({ action = "toggle" })
)

-- Toggle fullscreen
hl.bind(
    mainMod .. " + F",
    hl.dsp.window.fullscreen()
)

-- Toggle pseudo-tiling (dwindle)
hl.bind(
    mainMod .. " + P",
    hl.dsp.window.pseudo()
)

-- Toggle split direction (dwindle)
hl.bind(
    mainMod .. " + J",
    hl.dsp.layout("togglesplit")
)

-- Move focus using arrow keys
hl.bind(mainMod .. " + LEFT",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + RIGHT", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + UP",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + DOWN",  hl.dsp.focus({ direction = "down" }))

-- Move focus using Vim-style keys
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + SEMICOLON", hl.dsp.focus({ direction = "down" }))

-- Move windows using Vim-style keys
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + SEMICOLON", hl.dsp.window.move({ direction = "down" }))
