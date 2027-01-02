--
-- Copyright (c) 2027, Mupen64 Organization (https://github.com/mupen64)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

---@type table<string, StyleNinesliceEntry>
local nineslice_metadata = dofile(Redux.STYLES_PATH .. 'nineslice_metadata.lua')

---@param hex string
local function uniform_color(hex)
    return {
        [1] = ugui.color_source_to_rgba8(hex),
        [2] = ugui.color_source_to_rgba8(hex),
        [3] = ugui.color_source_to_rgba8(hex),
        [0] = ugui.color_source_to_rgba8(hex),
    }
end

---@param style_name string
local function create_base_style(style_name)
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
            back = uniform_color('#FFFFFF'),
            outline = uniform_color('#000000'),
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

---@param style_name string
local function create_windows_dark_style(style_name)
    local theme = create_base_style(style_name)
    theme.background_color = ugui.color_source_to_rgba8('#393939')
    theme.textbox.selection = ugui.color_source_to_rgba8('#0078D7')
    theme.numberbox.selection = ugui.color_source_to_rgba8('#0078D7')
    theme.font_name = 'MS Sans Serif'
    theme.button.text = {
        [1] = ugui.color_source_to_rgba8('#FFFFFF'),
        [2] = ugui.color_source_to_rgba8('#FFFFFF'),
        [3] = ugui.color_source_to_rgba8('#FFFFFF'),
        [0] = ugui.color_source_to_rgba8('#838383'),
    }
    theme.textbox.text = {
        [1] = ugui.color_source_to_rgba8('#FFFFFF'),
        [2] = ugui.color_source_to_rgba8('#FFFFFF'),
        [3] = ugui.color_source_to_rgba8('#FFFFFF'),
        [0] = ugui.color_source_to_rgba8('#6D6D6D'),
    }
    theme.listbox_item.text = {
        [1] = ugui.color_source_to_rgba8('#FFFFFF'),
        [2] = ugui.color_source_to_rgba8('#FFFFFF'),
        [3] = ugui.color_source_to_rgba8('#FFFFFF'),
        [0] = ugui.color_source_to_rgba8('#D1D1D1'),
    }
    theme.joystick.back = uniform_color('#00000000')
    theme.joystick.outline = uniform_color('#9B9B9B')
    theme.joystick.inner_mag = uniform_color('#66666622')
    theme.joystick.outer_mag = uniform_color('#666666')
    theme.joystick.line = uniform_color('#AAAAAA')
    theme.joystick.tip = uniform_color('#BBBBBB')
    return theme
end

local windows_11 = create_base_style('windows-11')
windows_11.menu = {
    back = uniform_color('#F9F9F9'),
    border = uniform_color('#E5E5E5'),
}
windows_11.menu_item = {
    back = {
        [1] = ugui.color_source_to_rgba8('#00000000'),
        [2] = ugui.color_source_to_rgba8('#F0F0F0'),
        [3] = ugui.color_source_to_rgba8('#F0F0F0'),
        [0] = ugui.color_source_to_rgba8('#00000000'),
    },
    border = {
        [1] = ugui.color_source_to_rgba8('#00000000'),
        [2] = ugui.color_source_to_rgba8('#F0F0F0'),
        [3] = ugui.color_source_to_rgba8('#F0F0F0'),
        [0] = ugui.color_source_to_rgba8('#00000000'),
    },
}

local windows_11_dark = create_windows_dark_style('windows-11-dark')

local windows_10 = create_base_style('windows-10')

local windows_10_dark = create_windows_dark_style('windows-10-dark')

local windows_3_pink = create_base_style('windows-3-pink')
windows_3_pink.background_color = {r = 54, g = 30, b = 53}
windows_3_pink.font_size = 11.4
windows_3_pink.font_name = 'Consolas'
windows_3_pink.cleartype = false
windows_3_pink.button.text = {
    [1] = ugui.color_source_to_rgba8('#000000'),
    [2] = ugui.color_source_to_rgba8('#000000'),
    [3] = ugui.color_source_to_rgba8('#000000'),
    [0] = ugui.color_source_to_rgba8('#838383'),
}
windows_3_pink.textbox.text = {
    [1] = ugui.color_source_to_rgba8('#FFFFFF'),
    [2] = ugui.color_source_to_rgba8('#FFFFFF'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#6D6D6D'),
}
windows_3_pink.listbox_item.text = {
    [1] = ugui.color_source_to_rgba8('#FFFFFF'),
    [2] = ugui.color_source_to_rgba8('#FFFFFF'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#D1D1D1'),
}
windows_3_pink.joystick.back = uniform_color('#00000000')
windows_3_pink.joystick.outline = uniform_color('#2D022B')
windows_3_pink.joystick.inner_mag = uniform_color('#2D022B22')
windows_3_pink.joystick.outer_mag = uniform_color('#2D022B')
windows_3_pink.joystick.line = uniform_color('#2D022B')
windows_3_pink.joystick.tip = uniform_color('#560453')

local windows_7 = create_base_style('windows-7')
windows_7.background_color = {r = 234, g = 235, b = 236}
windows_7.font_name = 'MS Sans Serif'

local windows_xp = create_base_style('windows-xp')
windows_xp.background_color = {r = 236, g = 233, b = 216}
windows_xp.font_size = 11.4
windows_xp.font_name = 'Tahoma'
windows_xp.cleartype = false

local input_direction = create_base_style('input-direction')
input_direction.background_color = ugui.color_source_to_rgba8('#222222')
input_direction.button.text = {
    [1] = ugui.color_source_to_rgba8('#000000'),
    [2] = ugui.color_source_to_rgba8('#FFFFFF'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#838383'),
}
input_direction.textbox.text = {
    [1] = ugui.color_source_to_rgba8('#FFFFFF'),
    [2] = ugui.color_source_to_rgba8('#FFFFFF'),
    [3] = ugui.color_source_to_rgba8('#000000'),
    [0] = ugui.color_source_to_rgba8('#6D6D6D'),
}
input_direction.listbox_item.text = {
    [1] = ugui.color_source_to_rgba8('#FFFFFF'),
    [2] = ugui.color_source_to_rgba8('#FFFFFF'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#D1D1D1'),
}
input_direction.joystick.back = uniform_color('#222222')
input_direction.joystick.outline = uniform_color('#FFFFFF')
input_direction.joystick.inner_mag = uniform_color('#FF000022')
input_direction.joystick.outer_mag = uniform_color('#FF0000')
input_direction.joystick.line = uniform_color('#00FF08')
input_direction.joystick.tip = uniform_color('#FF0000')

local crackhex = create_base_style('crackhex')
crackhex.font_name = 'Consolas'
crackhex.background_color = ugui.color_source_to_rgba8('#222222')
crackhex.textbox.selection = ugui.color_source_to_rgba8('#A8294BFF')
crackhex.numberbox.selection = ugui.color_source_to_rgba8('#A8294BFF')
crackhex.button.text = {
    [1] = ugui.color_source_to_rgba8('#F7A8B8'),
    [2] = ugui.color_source_to_rgba8('#000000'),
    [3] = ugui.color_source_to_rgba8('#000000'),
    [0] = ugui.color_source_to_rgba8('#838383'),
}
crackhex.textbox.text = {
    [1] = ugui.color_source_to_rgba8('#F7A8B8'),
    [2] = ugui.color_source_to_rgba8('#000000'),
    [3] = ugui.color_source_to_rgba8('#000000'),
    [0] = ugui.color_source_to_rgba8('#6D6D6D'),
}
crackhex.listbox_item.text = {
    [1] = ugui.color_source_to_rgba8('#F7A8B8'),
    [2] = ugui.color_source_to_rgba8('#F7A8B8'),
    [3] = ugui.color_source_to_rgba8('#000000'),
    [0] = ugui.color_source_to_rgba8('#D1D1D1'),
}
crackhex.joystick.back = uniform_color('#00000000')
crackhex.joystick.outline = uniform_color('#386A87')
crackhex.joystick.inner_mag = uniform_color('#55A0CC22')
crackhex.joystick.outer_mag = uniform_color('#55A0CC')
crackhex.joystick.line = uniform_color('#EEAFC0')
crackhex.joystick.tip = uniform_color('#EEAFC0')
crackhex.menu = {
    back = uniform_color('#1A1A1C'),
    border = uniform_color('#386A87'),
}
crackhex.menu_item = {
    back = {
        [1] = ugui.color_source_to_rgba8('#00000000'),
        [2] = ugui.color_source_to_rgba8('#73CFF4'),
        [3] = ugui.color_source_to_rgba8('#73CFF4'),
        [0] = ugui.color_source_to_rgba8('#00000000'),
    },
    border = {
        [1] = ugui.color_source_to_rgba8('#00000000'),
        [2] = ugui.color_source_to_rgba8('#00091E'),
        [3] = ugui.color_source_to_rgba8('#00091E'),
        [0] = ugui.color_source_to_rgba8('#00000000'),
    },
    text = {
        [1] = ugui.color_source_to_rgba8('#F7A8B8'),
        [2] = ugui.color_source_to_rgba8('#000000'),
        [3] = ugui.color_source_to_rgba8('#000000'),
        [0] = ugui.color_source_to_rgba8('#F7A8B8'),
    },
}

local neptune = create_base_style('neptune')
neptune.background_color = {r = 24, g = 27, b = 40}
neptune.textbox.selection = ugui.color_source_to_rgba8('#6EE4E7')
neptune.numberbox.selection = ugui.color_source_to_rgba8('#6EE4E7')
neptune.button.text = {
    [1] = ugui.color_source_to_rgba8('#C2C6D0'),
    [2] = ugui.color_source_to_rgba8('#0D1016'),
    [3] = ugui.color_source_to_rgba8('#4B0054'),
    [0] = ugui.color_source_to_rgba8('#838383'),
}
neptune.textbox.text = {
    [1] = ugui.color_source_to_rgba8('#C2C6D0'),
    [2] = ugui.color_source_to_rgba8('#C2C6D0'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#6D6D6D'),
}
neptune.listbox_item.text = {
    [1] = ugui.color_source_to_rgba8('#C2C6D0'),
    [2] = ugui.color_source_to_rgba8('#C2C6D0'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#D1D1D1'),
}
neptune.joystick.back = uniform_color('#00000000')
neptune.joystick.outline = uniform_color('#6EE4E7')
neptune.joystick.inner_mag = uniform_color('#55A0CC22')
neptune.joystick.outer_mag = uniform_color('#99DADB')
neptune.joystick.line = uniform_color('#D05DF3')
neptune.joystick.tip = uniform_color('#D05DF3')
neptune.menu = {
    back = uniform_color('#1E2233'),
    border = uniform_color('#00091E'),
}
neptune.menu_item = {
    back = {
        [1] = ugui.color_source_to_rgba8('#00000000'),
        [2] = ugui.color_source_to_rgba8('#6EE4E7'),
        [3] = ugui.color_source_to_rgba8('#6EE4E7'),
        [0] = ugui.color_source_to_rgba8('#00000000'),
    },
    border = {
        [1] = ugui.color_source_to_rgba8('#00000000'),
        [2] = ugui.color_source_to_rgba8('#141721'),
        [3] = ugui.color_source_to_rgba8('#141721'),
        [0] = ugui.color_source_to_rgba8('#00000000'),
    },
    text = {
        [1] = ugui.color_source_to_rgba8('#C2C6D0'),
        [2] = ugui.color_source_to_rgba8('#0D1016'),
        [3] = ugui.color_source_to_rgba8('#4B0054'),
        [0] = ugui.color_source_to_rgba8('#838383'),
    },
}

local steam = create_base_style('steam')
steam.background_color = ugui.color_source_to_rgba8('#4C5945')
steam.textbox.selection = ugui.color_source_to_rgba8('#4FA33D')
steam.numberbox.selection = ugui.color_source_to_rgba8('#4FA33D')
steam.font_size = 11.4
steam.font_name = 'Tahoma'
steam.cleartype = false
steam.button.text = {
    [1] = ugui.color_source_to_rgba8('#FFFFFF'),
    [2] = ugui.color_source_to_rgba8('#FFFFFF'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#838383'),
}
steam.textbox.text = {
    [1] = ugui.color_source_to_rgba8('#FFFFFF'),
    [2] = ugui.color_source_to_rgba8('#FFFFFF'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#6D6D6D'),
}
steam.listbox_item.text = {
    [1] = ugui.color_source_to_rgba8('#FFFFFF'),
    [2] = ugui.color_source_to_rgba8('#FFFFFF'),
    [3] = ugui.color_source_to_rgba8('#FFFFFF'),
    [0] = ugui.color_source_to_rgba8('#D1D1D1'),
}
steam.joystick.back = uniform_color('#00000000')
steam.joystick.outline = uniform_color('#4FA33D')
steam.joystick.inner_mag = uniform_color('#4FA33D22')
steam.joystick.outer_mag = uniform_color('#4FA33D')
steam.joystick.line = uniform_color('#00CE4B')
steam.joystick.tip = uniform_color('#00CE4B')

---@class StyleDefinition
---@field id string
---@field name string
---@field theme table

---@type StyleDefinition[]
return {
    {id = 'windows-11', name = 'Windows 11', theme = windows_11},
    {id = 'windows-11-dark', name = 'Windows 11 Dark', theme = windows_11_dark},
    {id = 'windows-10', name = 'Windows 10', theme = windows_10},
    {id = 'windows-10-dark', name = 'Windows 10 Dark', theme = windows_10_dark},
    {id = 'windows-3-pink', name = 'Windows 3 Pink', theme = windows_3_pink},
    {id = 'windows-7', name = 'Windows 7', theme = windows_7},
    {id = 'windows-xp', name = 'Windows XP', theme = windows_xp},
    {id = 'input-direction', name = 'InputDirection', theme = input_direction},
    {id = 'crackhex', name = 'Crackhex', theme = crackhex},
    {id = 'neptune', name = 'Neptune', theme = neptune},
    {id = 'steam', name = 'Steam', theme = steam},
}
