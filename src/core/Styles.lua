--
-- Copyright (c) 2027, Mupen64 Organization (https://github.com/mupen64)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

Styles = {}

---@type StyleDefinition[]
local style_definitions = dofile(Redux.STYLES_PATH .. 'styles.lua')
local atlas_path = Redux.STYLES_PATH .. 'styles.png'

---@type string[]
local style_names = {}

---@type unknown TODO: Type!
local current_style = {}
local current_style_index
local cached_system_theme

local standard_styler_params_clone = ugui.internal.deep_clone(ugui.standard_styler.params)

for i = 1, #style_definitions, 1 do
    style_names[i] = style_definitions[i].name
end

local function resolved_style_index()
    if Settings.active_style_index == 0 then
        return cached_system_theme == 'dark' and Settings.dark_style_index or Settings.light_style_index
    end
    return Settings.active_style_index
end

Styles.update_style = function()
    local index = resolved_style_index()
    local style = style_definitions[index]

    local theme = ugui.internal.deep_clone(style.theme)
    theme.path = atlas_path
    theme = deep_merge(ugui.internal.deep_clone(standard_styler_params_clone), theme)

    current_style = {
        name = style.name,
        theme = theme,
    }
    current_style_index = index

    local mod_theme = ugui.internal.deep_clone(theme)

    ugui.standard_styler.params = mod_theme
    ugui.standard_styler.params.tabcontrol.rail_size = grid_rect(0, 0, 0, 1).height
    ugui.standard_styler.params.tabcontrol.draw_frame = false
    ugui.standard_styler.params.tabcontrol.gap_x = Settings.grid_gap
    ugui.standard_styler.params.tabcontrol.gap_y = Settings.grid_gap

    local prev_draw_icon = ugui.standard_styler.draw_icon
    ugui.apply_nineslice(mod_theme)
    ugui.standard_styler.draw_icon = prev_draw_icon
end

Styles.refresh_system_style = function()
    local system_theme = emu.get_pref('theme')
    if system_theme == cached_system_theme then
        return
    end
    cached_system_theme = system_theme

    if Settings.active_style_index == 0 and resolved_style_index() ~= current_style_index then
        Styles.update_style()
    end
end

Styles.theme = function()
    return current_style.theme
end

Styles.theme_names = function()
    return style_names
end

Styles.style_options = function()
    local options = { 'System' }
    for i = 1, #style_names do
        options[#options + 1] = style_names[i]
    end
    return options
end
