-- Pull wezterm API
local wezterm = require("wezterm")
local keybindings = require("keybindings")
local themes = require("themes")
-- Plugin to allow motions between nvim and wezterm panes.
local smart_splits = wezterm.plugin.require('https://github.com/mrjones2014/smart-splits.nvim')
-- Plugin to allow session savings/persistance for workspaces
local sessions = wezterm.plugin.require("https://github.com/abidibo/wezterm-sessions")

if not wezterm.config_builder then
    error("Wezterm.config_builder is not available!")
end

local config = wezterm.config_builder()
config.max_fps = 120
config.enable_kitty_keyboard = true

-- Register unified `dusk-distilled` (dark) & `dusk-dawn` (light) schemes and follow OS appearance
config.color_schemes = themes.schemes
local active_scheme = themes.detect_scheme()
config.color_scheme = active_scheme
config.font = wezterm.font { family = "Maple Mono NF", weight = "DemiBold" }
config.font_rules = {
    -- Keep dim/secondary text (`Intensity = Half`, e.g. thought traces & metadata) at Medium
    -- instead of dropping to wispy Light (300), and lift Bold to ExtraBold (800) so bold
    -- keywords preserve strong weight contrast against DemiBold (600) base text.
    {
        intensity = "Half",
        italic = false,
        font = wezterm.font { family = "Maple Mono NF", weight = "Medium" },
    },
    {
        intensity = "Half",
        italic = true,
        font = wezterm.font { family = "Maple Mono NF", weight = "Medium", style = "Italic" },
    },
    {
        intensity = "Bold",
        italic = false,
        font = wezterm.font { family = "Maple Mono NF", weight = "ExtraBold" },
    },
    {
        intensity = "Bold",
        italic = true,
        font = wezterm.font { family = "Maple Mono NF", weight = "ExtraBold", style = "Italic" },
    },
}
config.font_size = 14
config.bold_brightens_ansi_colors = "No"
config.audible_bell = 'Disabled'

-- Get rid of the tab bar and put the status bar in the bottom.
config.enable_tab_bar = false
config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = true
config.show_tabs_in_tab_bar = false
config.show_new_tab_button_in_tab_bar = false

-- Whole window settings
config.adjust_window_size_when_changing_font_size = false
config.scrollback_lines = 5000
config.window_background_opacity = 1.0
-- Keep all panes uniform brightness (no dimming on inactive splits)
config.inactive_pane_hsb = {
    saturation = 1.0,
    brightness = 1.0,
}

local default_padding = {
    left = "1.5cell",
    right = "1.5cell",
    top = "0.50cell",
    bottom = "0.50cell",
}
config.window_padding = default_padding

-- Remove the top macos bar and set the tab bar font
config.window_decorations = "RESIZE|MACOS_FORCE_SQUARE_CORNERS"

config.window_frame = themes.build_window_frame(active_scheme)

-- PLUGIN: sessions
-- https://github.com/abidibo/wezterm-sessions/
sessions.apply_to_config(config)

-- Assign keybindings
keybindings.apply(config)

-- PLUGIN: smart-splits (`Ctrl+hjkl` move, `Opt+Shift+hjkl` resize everywhere)
-- https://github.com/mrjones2014/smart-splits.nvim?tab=readme-ov-file#wezterm
smart_splits.apply_to_config(config, {
    direction_keys = {
        move = { "h", "j", "k", "l" },
        resize = { "H", "J", "K", "L" },
    },
    modifiers = {
        move = "CTRL",
        resize = "META|SHIFT",
    },
})

-- Zero-socket OSC 1337 bridge so Neovim inside isolated VMs (`sb --vm`) or SSH
-- can cross outer split edges into host WezTerm panes without `wezterm cli`.
wezterm.on("user-var-changed", function(window, pane, name, value)
    if name == "SMART_SPLITS_NAV" then
        local dir = value:match("^(%a+)")
        if dir == "Left" or dir == "Right" or dir == "Up" or dir == "Down" then
            window:perform_action(wezterm.action.ActivatePaneDirection(dir), pane)
        end
    elseif name == "SMART_SPLITS_RESIZE" then
        local dir, amount = value:match("^(%a+):(%d+)")
        if (dir == "Left" or dir == "Right" or dir == "Up" or dir == "Down") and amount then
            window:perform_action(wezterm.action.AdjustPaneSize({ dir, tonumber(amount) }), pane)
        end
    end
end)

return config
