-- =========================================
-- APPLICATION KEYBINDINGS
-- =========================================

local programs = require("config.programs")

local mainMod = "SUPER"

-- Terminal
hl.bind(
    mainMod .. " + RETURN",
    hl.dsp.exec_cmd(programs.terminal)
)

-- Application launcher
hl.bind(
    mainMod .. " + SPACE",
    hl.dsp.exec_cmd(programs.launcher)
)

-- Lock screen
hl.bind(
    mainMod .. " + ESCAPE",
    hl.dsp.exec_cmd("hyprlock")
)
