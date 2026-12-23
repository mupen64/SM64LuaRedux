--
-- Copyright (c) 2026, Mupen64 Organization (https://github.com/mupen64)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

---@type table<string, StyleNinesliceEntry>
local nineslice_metadata = dofile(Redux.STYLES_PATH .. 'nineslice_metadata.lua')

---@param style_name string
function get_base_style(style_name)
    local slices = assert(
        nineslice_metadata[style_name],
        string.format('Missing nineslice metadata for style "%s"', tostring(style_name))
    )

    return {
        background_color = ugui.color_source_to_rgba8('#F0F0F0'),

        font_name = 'MS Sans Serif',
        font_size = 12,

        icon_size = 10,

        button = {
            text = {
                [1] = ugui.color_source_to_rgba8('#000000'),
                [2] = ugui.color_source_to_rgba8('#000000'),
                [3] = ugui.color_source_to_rgba8('#000000'),
                [0] = ugui.color_source_to_rgba8('#838383'),
            },

            states = ugui.internal.deep_clone(slices.button.states),
        },
        textbox = {
            item_height = 15,
            selection = ugui.color_source_to_rgba8('#0078D7'),

            text = {
                [1] = ugui.color_source_to_rgba8('#000000'),
                [2] = ugui.color_source_to_rgba8('#000000'),
                [3] = ugui.color_source_to_rgba8('#000000'),
                [0] = ugui.color_source_to_rgba8('#6D6D6D'),
            },

            states = ugui.internal.deep_clone(slices.textbox.states),
        },
        numberbox = {
            selection = ugui.color_source_to_rgba8('#0078D7'),
        },
        listbox = {
            text = {
                [1] = ugui.color_source_to_rgba8('#000000'),
                [2] = ugui.color_source_to_rgba8('#000000'),
                [3] = ugui.color_source_to_rgba8('#FFFFFF'),
                [0] = ugui.color_source_to_rgba8('#CCCCCC'),
            },
            states = ugui.internal.deep_clone(slices.listbox.states),
        },
        listbox_item = {
            states = ugui.internal.deep_clone(slices.listbox_item.states),
        },
        scrollbar_thumb = {
            states = ugui.internal.deep_clone(slices.scrollbar_thumb.states),
        },
        joystick = {
            back = {
                [1] = ugui.color_source_to_rgba8('#FFFFFF'),
                [2] = ugui.color_source_to_rgba8('#FFFFFF'),
                [3] = ugui.color_source_to_rgba8('#FFFFFF'),
                [0] = ugui.color_source_to_rgba8('#FFFFFF'),
            },
            outline = {
                [1] = ugui.color_source_to_rgba8('#000000'),
                [2] = ugui.color_source_to_rgba8('#000000'),
                [3] = ugui.color_source_to_rgba8('#000000'),
                [0] = ugui.color_source_to_rgba8('#000000'),
            },
            tip = {
                [1] = ugui.color_source_to_rgba8('#FF0000'),
                [2] = ugui.color_source_to_rgba8('#FF0000'),
                [3] = ugui.color_source_to_rgba8('#FF0000'),
                [0] = ugui.color_source_to_rgba8('#FF8080'),
            },
            line = {
                [1] = ugui.color_source_to_rgba8('#0000FF'),
                [2] = ugui.color_source_to_rgba8('#0000FF'),
                [3] = ugui.color_source_to_rgba8('#0000FF'),
                [0] = ugui.color_source_to_rgba8('#8080FF'),
            },
            inner_mag = {
                [1] = ugui.color_source_to_rgba8('#FF000022'),
                [2] = ugui.color_source_to_rgba8('#FF000022'),
                [3] = ugui.color_source_to_rgba8('#FF000022'),
                [0] = ugui.color_source_to_rgba8('#00000000'),
            },
            outer_mag = {
                [1] = ugui.color_source_to_rgba8('#FF0000'),
                [2] = ugui.color_source_to_rgba8('#FF0000'),
                [3] = ugui.color_source_to_rgba8('#FF0000'),
                [0] = ugui.color_source_to_rgba8('#FF8080'),
            },
            mag_thicknesses = {
                [1] = 2,
                [2] = 2,
                [3] = 2,
                [0] = 2,
            },
        },
        scrollbar_rail = ugui.internal.deep_clone(slices.scrollbar_rail),
    }
end
