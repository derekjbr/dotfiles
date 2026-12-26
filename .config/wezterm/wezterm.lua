
local wezterm = require 'wezterm'

local config = wezterm.config_builder()

-- Eldergrove appearance
config.font_size = 12.5

config.colors = {
  foreground = '#E6E8D9',
  background = '#17251E',
  cursor_bg = '#F0D9A0',
  cursor_fg = '#17251E',
  cursor_border = '#F0D9A0',
  selection_bg = '#64845E',
  selection_fg = '#FFFFFF',

  scrollbar_thumb = '#3D5544',
  split = '#3D5544',

  ansi = {
    '#17251E',
    '#C47D59',
    '#829B70',
    '#D6B878',
    '#7895A5',
    '#A58BAA',
    '#77A99A',
    '#D8DCCB',
  },

  brights = {
    '#526354',
    '#E08E69',
    '#A4BE8C',
    '#F0D9A0',
    '#9BB8C7',
    '#C2A9C9',
    '#9AC7B7',
    '#F2F0E5',
  },

  tab_bar = {
    background = '#17251E',
    active_tab = {
      bg_color = '#293B30',
      fg_color = '#F0D9A0',
    },
    inactive_tab = {
      bg_color = '#202F26',
      fg_color = '#A9B99F',
    },
    inactive_tab_hover = {
      bg_color = '#3D5544',
      fg_color = '#FFFFFF',
    },
    new_tab = {
      bg_color = '#17251E',
      fg_color = '#A9B99F',
    },
    new_tab_hover = {
      bg_color = '#3D5544',
      fg_color = '#FFFFFF',
    },
  },
}

-- Window appearance
config.window_decorations = 'NONE'

config.window_background_opacity = 0.88
config.text_background_opacity = 1.0

config.window_padding = {
  left = 8,
  right = 8,
  top = 8,
  bottom = 8,
}

-- Tabs
config.enable_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.use_fancy_tab_bar = false

-- Performance and usability
config.scrollback_lines = 10000
config.audible_bell = 'Disabled'

-- Font zoom controls
config.keys = {
  {
    key = '=',
    mods = 'CTRL',
    action = wezterm.action.IncreaseFontSize,
  },
  {
    key = '-',
    mods = 'CTRL',
    action = wezterm.action.DecreaseFontSize,
  },
  {
    key = '0',
    mods = 'CTRL',
    action = wezterm.action.ResetFontSize,
  },
}

return config

