--
-- Copyright (c) 2026, Mupen64 Organization (https://github.com/mupen64)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

Drawing = {
    initial_size = nil,
    size = nil,
    scale = 1,
    offset_stack = {},
}



function Drawing.size_up()
    local window = emu.main_window()
    local initial_size = window:size()
    Drawing.initial_size = {width = initial_size.x, height = initial_size.y}
    Drawing.scale = (initial_size.y - 23) / 600
    Drawing.scale = MoreMaths.round(Drawing.scale, 2)

    local extra_space = (Settings.grid_size * 8) * Drawing.scale
    window:resize(math.floor(initial_size.x + extra_space), initial_size.y)
    local size = window:size()
    Drawing.size = {width = size.x, height = size.y}
    print('Scale factor ' .. Drawing.scale)
end

function Drawing.size_down()
    local window = emu.main_window()
    window:resize(Drawing.initial_size.width, window:size().y)
end

local function adjust_rect(rect)
    for _, value in pairs(Drawing.offset_stack) do
        rect.x = rect.x + value.x
        rect.y = rect.y + value.y
    end
    return rect
end
local function adjust_raw_rect(rect)
    for _, value in pairs(Drawing.offset_stack) do
        rect[1] = rect[1] + value.x
        rect[2] = rect[2] + value.y
    end
    return rect
end

function grid(x, y, x_span, y_span, abs, gap)
    if not gap then
        gap = Settings.grid_gap
    end
    if not x_span then
        x_span = 1
    end
    if not y_span then
        y_span = 1
    end

    local baseline_x = abs and 0 or Drawing.initial_size.width / Drawing.scale

    local rect = {
        baseline_x + (Settings.grid_size * x) + gap,
        (Settings.grid_size * y) + gap,
        (Settings.grid_size * x_span) - gap * 2,
        (Settings.grid_size * y_span) - gap * 2,
    }

    return adjust_raw_rect({ rect[1], rect[2], rect[3], rect[4] })
end

function Drawing.push_offset(x, y)
    Drawing.offset_stack[#Drawing.offset_stack + 1] = { x = x, y = y }
end

function Drawing.pop_offset()
    if #Drawing.offset_stack == 0 then
        return
    end
    table.remove(Drawing.offset_stack, #Drawing.offset_stack)
end

function Drawing.map_rect(rectangle)
    return {
        x = rectangle.x * Drawing.scale,
        y = rectangle.y * Drawing.scale,
        width = rectangle.width * Drawing.scale,
        height = rectangle.height * Drawing.scale,
    }
end

function Drawing.map_point(point)
    return {
        x = point.x * Drawing.scale,
        y = point.y * Drawing.scale,
    }
end

---Draws a setting item list.
---@param items { text: fun(): string, func: fun(rect: UguiRect) }[] An array of setting items with their names and control spawning functions.
---@param pos UguiVector2 The initial position of the settings list in grid coordinates.
function Drawing.setting_list(items, pos)
    local theme = Styles.theme()
    local foreground_color = Drawing.foreground_color()

    local y = pos.y
    for i = 1, #items, 1 do
        local item = items[i]
        ---@cast item { text: fun(): string, func: fun(rect: Rectangle) }

        ugui.label({
            uid = UID.SettingListLabelBase + i,
            rectangle = grid_rect(pos.x, y, 8, 0.5),
            text = item.text(),
            color = foreground_color,
            font_size = theme.font_size * 1.25,
            font_name = theme.font_name,
            align_x = ugui.alignment['start'],
            align_y = ugui.alignment.center,
        })

        ---@diagnostic disable-next-line: undefined-field
        item.func(grid_rect(pos.x, y + 0.6, 4, 1))
        y = y + 1.75
    end
end

---@param background_color ColorSource The background color, in any form BreitbandGraphics accepts.
---@return boolean
function Drawing.is_light_color(background_color)
    local color = BreitbandGraphics.float_to_color(BreitbandGraphics.color_to_float(background_color))
    local luminance = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b
    return luminance > 186
end

---@param background_color ColorSource The background color, in any form BreitbandGraphics accepts.
---@return UguiRGBA8
function Drawing.foreground_color_for(background_color)
    local foreground_color = Drawing.is_light_color(background_color) and '#000000' or '#FFFFFF'
    return ugui.color_source_to_rgba8(foreground_color)
end

function Drawing.IsLightMode()
    return Drawing.is_light_color(Styles.theme().background_color)
end

function Drawing.foreground_color()
    return Drawing.foreground_color_for(Styles.theme().background_color)
end

function grid_rect(x, y, x_span, y_span, gap)
    local value = grid(x, y, x_span, y_span, false, gap)
    return {
        x = value[1],
        y = value[2],
        width = value[3],
        height = value[4],
    }
end

function grid_rect_abs(x, y, x_span, y_span, gap)
    local value = grid(x, y, x_span, y_span, true, gap)
    return {
        x = value[1],
        y = value[2],
        width = value[3],
        height = value[4],
    }
end
