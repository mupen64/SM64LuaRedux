--
-- Copyright (c) 2027, Mupen64 Organization (https://mupen64.com)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

local UID = UIDProvider.allocate_once('Visualizer', function(enum_next)
    return {
        Joystick = enum_next(),
        JoystickX = enum_next(),
        JoystickY = enum_next(),
        Labels = enum_next(UIDProvider.unknown),
    }
end)

-- The layout and type scale follow sm64-viz. All distances are in unscaled units.
local MARGIN <const> = 10
local SECTION_GAP <const> = 10
local JOYSTICK_SIZE <const> = 160

-- Type sizes relative to the theme's font size, equal to sm64-viz's 14, 16 and 20 at the usual size of 12.
local FONT_SMALL_FACTOR <const> = 7 / 6
local FONT_MEDIUM_FACTOR <const> = 4 / 3
local FONT_LARGE_FACTOR <const> = 5 / 3
local MIN_FONT_FACTOR <const> = 0.5

local LARGE <const> = {
    yaw_facing = true,
    h_spd = true,
    v_spd = true,
}

-- The rows' order, which is sm64-viz's, followed by the variables it doesn't show. It is independent of the order
-- chosen in settings, which only decides what is shown here.
---@type string[]
local ROW_ORDER <const> = {
    'yaw_facing',
    'yaw_intended',
    'h_spd',
    'xz_movement',
    'spd_efficiency',
    'v_spd',
    'position_x',
    'position_y',
    'position_z',
    'action',
    'pitch',
    'yaw_vel',
    'pitch_vel',
    'rng',
    'global_timer',
    'moved_dist',
}

-- Rows which start a new group, marked by a separator.
local SEPARATED <const> = {
    yaw_facing = true,
    h_spd = true,
    v_spd = true,
    action = true,
}

-- The space above a row. It shrinks from `preferred` towards `min` when the rows don't fit.
local ROW_GAP <const> = { preferred = 4, min = 0 }
local SEPARATOR_GAP <const> = { preferred = 13, min = 5 }

local SEPARATOR_INDENT <const> = 40
local SEPARATOR_ALPHA <const> = 0.1
local CAPTION_ALPHA <const> = 0.85

-- The minimum difference in brightness, out of 255, between the controller's outlines and the background.
local MIN_OUTLINE_CONTRAST <const> = 32

-- The minimum space between a row's label and its value.
local COLUMN_GAP <const> = 8

-- A large row's parenthesized part, such as the "(S: 31.9)" of "31.9 (S: 31.9)", is set in the small size.
local DETAIL_GAP <const> = 5
-- How far the detail may be scaled down to stay on the row's line. Beyond that, it moves to a line of its own.
local MIN_DETAIL_SCALE <const> = 0.75
-- The baseline's position within a line, used to align two sizes of text.
local BASELINE <const> = 0.77

---@type { input: string, text: string, color: string, shape: "ellipse"|"rect", x: number, y: number, width: number, height: number, font_name: string? }[]
local BUTTONS <const> = {
    { input = 'A',      text = 'A', color = '#3366CC', shape = 'ellipse', x = 82,  y = 60, width = 29, height = 29 },
    { input = 'B',      text = 'B', color = '#009245', shape = 'ellipse', x = 63,  y = 31, width = 29, height = 29 },
    { input = 'start',  text = 'S', color = '#EE1C24', shape = 'ellipse', x = 31,  y = 60, width = 29, height = 29 },
    { input = 'R',      text = 'R', color = '#DDDDDD', shape = 'rect',    x = 98,  y = 0,  width = 72, height = 21 },
    { input = 'L',      text = 'L', color = '#DDDDDD', shape = 'rect',    x = 9,   y = 0,  width = 72, height = 21 },
    { input = 'Z',      text = 'Z', color = '#DDDDDD', shape = 'rect',    x = 0,   y = 30, width = 21, height = 59 },
    { input = 'Cleft',  text = '3', color = '#FFFF00', shape = 'ellipse', x = 116, y = 47, width = 21, height = 21, font_name = 'Marlett' },
    { input = 'Cright', text = '4', color = '#FFFF00', shape = 'ellipse', x = 155, y = 47, width = 21, height = 21, font_name = 'Marlett' },
    { input = 'Cup',    text = '5', color = '#FFFF00', shape = 'ellipse', x = 135, y = 28, width = 21, height = 21, font_name = 'Marlett' },
    { input = 'Cdown',  text = '6', color = '#FFFF00', shape = 'ellipse', x = 135, y = 68, width = 21, height = 21, font_name = 'Marlett' },
}
local BUTTONS_HEIGHT <const> = 89

---@class VisualizerRow
---@field label string
---@field value string
---@field detail string? The secondary part of the value, set smaller.
---@field size number The font size.
---@field height number The line height.
---@field detail_size number
---@field detail_height number
---@field stacked boolean? Whether the detail is on a line of its own.
---@field gap { preferred: number, min: number } The space above the row.
---@field separated boolean

---Collects the rows to be shown, at their preferred font sizes.
---@return VisualizerRow[]
local function collect_rows()
    local font_size = ugui.standard_styler.params.font_size

    local sample = emu.samplecount()
    local active = sample ~= 4294967295

    ---@type VisualizerRow[]
    local rows = {
        {
            label = active and 'Frame' or 'No movie playing',
            value = active and tostring(sample) or '',
            size = font_size * FONT_SMALL_FACTOR,
            height = 0,
            detail_size = 0,
            detail_height = 0,
            gap = ROW_GAP,
            separated = false,
        },
    }

    local visible = {}
    for _, variable in ipairs(Settings.variables) do
        visible[variable.identifier] = variable.visible
    end

    for _, id in ipairs(ROW_ORDER) do
        local entry = visible[id] and VarWatch.var_funcs[id]()

        if entry and entry.label then
            local factor = LARGE[id] and FONT_LARGE_FACTOR
                or id == 'action' and FONT_MEDIUM_FACTOR
                or FONT_SMALL_FACTOR
            local value, detail = entry.value, nil
            if LARGE[id] then
                local main, parenthesized = value:match('^(.-)%s*(%b())$')
                if main then
                    value, detail = main, parenthesized
                end
            end

            rows[#rows + 1] = {
                label = entry.label,
                value = value,
                detail = detail,
                size = font_size * factor,
                height = 0,
                detail_size = font_size * FONT_SMALL_FACTOR,
                detail_height = 0,
                gap = SEPARATED[id] and SEPARATOR_GAP or ROW_GAP,
                separated = SEPARATED[id] or false,
            }
        end
    end

    return rows
end

---@param text string
---@param size number
---@return number
local function text_width(text, size)
    return math.ceil(BreitbandGraphics.get_text_size(text, size, ugui.standard_styler.params.monospace_font_name).width)
end

---Measures the rows and computes how to fit them into a height: first by closing up the gaps, then by shrinking the text.
---@param rows VisualizerRow[]
---@param width number
---@param available_height number
---@return number spacing How far the gaps are from their minimum towards their preferred size, from 0 to 1.
local function fit_rows(rows, width, available_height)
    local font_name = ugui.standard_styler.params.monospace_font_name

    local text_height, min_gaps, preferred_gaps = 0, 0, 0
    for i, row in ipairs(rows) do
        row.height = math.ceil(BreitbandGraphics.get_text_size('0', row.size, font_name).height)
        text_height = text_height + row.height

        if row.detail then
            row.detail_height = math.ceil(BreitbandGraphics.get_text_size('0', row.detail_size, font_name).height)
            row.stacked = text_width(row.label, row.size) + COLUMN_GAP + text_width(row.value, row.size) + DETAIL_GAP +
                text_width(row.detail, row.detail_size) * MIN_DETAIL_SCALE > width
            if row.stacked then
                text_height = text_height + row.detail_height
            end
        end
        if i > 1 then
            min_gaps = min_gaps + row.gap.min
            preferred_gaps = preferred_gaps + row.gap.preferred
        end
    end

    if text_height + min_gaps > available_height then
        local factor = math.max(MIN_FONT_FACTOR, (available_height - min_gaps) / text_height)
        for _, row in ipairs(rows) do
            row.size = row.size * factor
            row.height = row.height * factor
            row.detail_size = row.detail_size * factor
            row.detail_height = row.detail_height * factor
        end
        return 0
    end

    if preferred_gaps <= min_gaps then
        return 1
    end
    return math.min(1, (available_height - text_height - min_gaps) / (preferred_gaps - min_gaps))
end

---Draws one row: the label on the left and the value on the right. Text which doesn't fit is scaled down.
---@param uid integer The first of the row's three UIDs.
---@param row VisualizerRow
---@param x number
---@param y number
---@param width number
local function draw_row(uid, row, x, y, width)
    local font_name = ugui.standard_styler.params.monospace_font_name
    local color = Drawing.foreground_color()
    local label_color = { r = color.r, g = color.g, b = color.b, a = math.floor(255 * CAPTION_ALPHA) }

    local label_width = text_width(row.label, row.size)
    local value_width = text_width(row.value, row.size)

    local detail_width = 0
    if row.detail and not row.stacked then
        local room = width - label_width - COLUMN_GAP - value_width - DETAIL_GAP
        detail_width = math.max(0, math.min(text_width(row.detail, row.detail_size), room))
    end
    local value_end = detail_width > 0 and width - detail_width - DETAIL_GAP or width

    -- The value gets the space the label leaves over, but a long label can't take more than half from a long value.
    label_width = math.min(label_width, math.max(value_end - COLUMN_GAP - value_width, value_end / 2))

    ugui.label({
        uid = uid,
        rectangle = { x = x, y = y, width = label_width + 1, height = row.height },
        text = row.label,
        plaintext = true,
        fit = true,
        color = label_color,
        font_size = row.size,
        font_name = font_name,
        align_x = ugui.alignment.start,
    })

    ugui.label({
        uid = uid + 1,
        rectangle = { x = x + label_width + COLUMN_GAP, y = y, width = value_end - label_width - COLUMN_GAP, height = row.height },
        text = row.value,
        plaintext = true,
        fit = true,
        color = color,
        font_size = row.size,
        font_name = font_name,
        align_x = ugui.alignment['end'],
    })

    if not row.detail then
        return
    end

    local detail_y = row.stacked and y + row.height or y + (row.height - row.detail_height) * BASELINE
    local detail_x = row.stacked and x or x + width - detail_width
    ugui.label({
        uid = uid + 2,
        rectangle = { x = detail_x, y = detail_y, width = row.stacked and width or detail_width + 1, height = row.detail_height },
        text = row.detail,
        plaintext = true,
        fit = true,
        color = label_color,
        font_size = row.detail_size,
        font_name = font_name,
        align_x = ugui.alignment['end'],
    })
end

---@param x number
---@param y number
---@param width number
local function draw_separator(x, y, width)
    local color = BreitbandGraphics.color_to_float(Drawing.foreground_color())
    color.a = SEPARATOR_ALPHA

    local pixel_y = math.floor(y * Drawing.scale) + 0.5
    BreitbandGraphics.draw_line(
        { x = math.floor((x + SEPARATOR_INDENT) * Drawing.scale), y = pixel_y },
        { x = math.floor((x + width) * Drawing.scale), y = pixel_y },
        color, 1)
end

---@param color ColorSource
---@return number # The perceived brightness, from 0 to 255.
local function brightness(color)
    local rgba = BreitbandGraphics.float_to_color(BreitbandGraphics.color_to_float(color))
    return 0.299 * rgba.r + 0.587 * rgba.g + 0.114 * rgba.b
end

---@param x number
---@param y number
local function draw_buttons(x, y)
    local params = ugui.standard_styler.params
    local background_color = Styles.theme().background_color

    -- The same outline as the theme's joystick, so the controller reads as one piece. Some themes draw that outline
    -- inside a bright frame, where it contrasts with the frame rather than the background.
    local outline_color = params.joystick.outline[1]
    if math.abs(brightness(outline_color) - brightness(background_color)) < MIN_OUTLINE_CONTRAST then
        outline_color = Drawing.foreground_color()
    end

    for _, button in ipairs(BUTTONS) do
        local rect = Drawing.map_rect({
            x = x + button.x,
            y = y + button.y,
            width = button.width,
            height = button.height,
        })
        local pressed = Joypad.input[button.input]

        if button.shape == 'ellipse' then
            if pressed then
                BreitbandGraphics.fill_ellipse(rect, button.color)
            end
            BreitbandGraphics.draw_ellipse(rect, outline_color, 1)
        else
            if pressed then
                BreitbandGraphics.fill_rectangle(rect, button.color)
            end
            BreitbandGraphics.draw_rectangle(rect, outline_color, 1)
        end

        BreitbandGraphics.draw_text2({
            text = button.text,
            rectangle = rect,
            font_name = button.font_name or params.monospace_font_name,
            font_size = params.font_size * FONT_MEDIUM_FACTOR * Drawing.scale,
            color = Drawing.foreground_color_for(pressed and button.color or background_color),
        })
    end
end

return {
    name = function() return Locales.msg.VISUALIZER_TAB_NAME end,
    draw = function()
        local origin = grid_rect(0, 0, 0, 0, 0)
        local panel_width = (Drawing.size.width - Drawing.initial_size.width) / Drawing.scale
        local x = origin.x + MARGIN
        local width = panel_width - MARGIN * 2
        local y = origin.y + MARGIN

        local stick_x = Engine.stick_for_input_x(Settings.tas)
        local stick_y = Engine.stick_for_input_y(Settings.tas)

        ugui.joystick({
            uid = UID.Joystick,
            rectangle = { x = x, y = y, width = JOYSTICK_SIZE, height = JOYSTICK_SIZE },
            position = {
                x = stick_x,
                y = -stick_y,
            },
        })

        local function place_stick_label(uid, label_y, text)
            local label_x = x + JOYSTICK_SIZE + SECTION_GAP
            ugui.label({
                uid = uid,
                rectangle = { x = label_x, y = label_y, width = x + width - label_x, height = 20 },
                text = text,
                fit = true,
                color = Drawing.foreground_color(),
                font_size = ugui.standard_styler.params.font_size * FONT_SMALL_FACTOR,
                font_name = ugui.standard_styler.params.monospace_font_name,
                align_x = ugui.alignment.start,
            })
        end

        local stick_center = y + JOYSTICK_SIZE / 2
        place_stick_label(UID.JoystickX, stick_center - 22, 'X ' .. MoreMaths.round(stick_x, 0))
        place_stick_label(UID.JoystickY, stick_center + 2, 'Y ' .. MoreMaths.round(stick_y, 0))

        y = y + JOYSTICK_SIZE + SECTION_GAP
        draw_buttons(x, y)
        y = y + BUTTONS_HEIGHT + SECTION_GAP

        -- The window's bottom, less the status bar, or the navbar's top when it is shown.
        local bottom = Settings.navbar_visible and grid_rect_abs(0, 16, 0, 0, 0).y or
            (Drawing.size.height - 23) / Drawing.scale

        local rows = collect_rows()
        local spacing = fit_rows(rows, width, bottom - y - ROW_GAP.preferred)

        for i, row in ipairs(rows) do
            if i > 1 then
                local gap = row.gap.min + (row.gap.preferred - row.gap.min) * spacing
                if row.separated then
                    draw_separator(x, y + gap / 2, width)
                end
                y = y + gap
            end

            draw_row(UID.Labels + (i - 1) * 3, row, x, y, width)
            y = y + row.height + (row.stacked and row.detail_height or 0)
        end
    end,
}
