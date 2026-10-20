--
-- Copyright (c) 2026, Mupen64 Organization (https://github.com/mupen64)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

local UID = UIDProvider.allocate_once('SettingsV6', function(enum_next)
    return {
        ActiveStyle = enum_next(),
        LightStyle = enum_next(),
        DarkStyle = enum_next(),
        Locale = enum_next(),
        NotificationStyle = enum_next(),
        Animations = enum_next(),
        RepaintThrottle = enum_next(),
        EnableManualOnJoystickInteract = enum_next(),
        LockHotkeysWhenControlActive = enum_next(),
        VisualGroup = enum_next(),
        InteractionGroup = enum_next(),
        VisualGroupLabel = enum_next(),
        InteractionGroupLabel = enum_next(),
        VisualItemLabelBase = enum_next(7),
        InteractionItemLabelBase = enum_next(2),
        LoadMapFile = enum_next(),
        Region = enum_next(),
        AutoDetect = enum_next(),
        DetectOnStart = enum_next(),
        MemoryGroup = enum_next(),
        MemoryGroupLabel = enum_next(),
        MemoryItemLabelBase = enum_next(4),
        Scrollbar = enum_next(),
        AngleFormat = enum_next(),
        DecimalPlaces = enum_next(),
        SelectedVar = enum_next(),
        MoveVarUp = enum_next(),
        MoveVarDown = enum_next(),
        HideVar = enum_next(),
        VarWatchGroup = enum_next(),
        VarWatchGroupLabel = enum_next(),
        NavbarCoverLabel = enum_next(),
        VarWatchItemLabelBase = enum_next(UIDProvider.unknown),
        HittestBlockHackPanel = enum_next(),
        GroupContentPanels = enum_next(4),
    }
end)

local VIEWPORT_HEIGHT = 16
local content_height = VIEWPORT_HEIGHT

local visual_items = {
    {
        text = function() return Locales.msg.SETTINGS_VISUALS_STYLE end,
        func = function(rect)
            local new_active_style_index, meta = ugui.combobox({
                uid = UID.ActiveStyle,
                rectangle = rect,
                items = Styles.style_options(),
                selected_index = Settings.active_style_index + 1,
            })

            if meta.signal_change == ugui.signal_change_states.ended then
                action.invoke(ACTION_SETTINGS_SET_STYLE, nil, nil, {
                    style = Styles.style_options()[new_active_style_index],
                })
            end
        end,
    },
    {
        visible = function() return Settings.active_style_index == 0 end,
        text = function() return Locales.msg.SETTINGS_VISUALS_LIGHT_STYLE end,
        func = function(rect)
            local index, meta = ugui.combobox({
                uid = UID.LightStyle,
                rectangle = rect,
                items = Styles.theme_names(),
                selected_index = Settings.light_style_index,
            })
            if meta.signal_change == ugui.signal_change_states.ended then
                action.invoke(ACTION_SETTINGS_SET_LIGHT_STYLE, nil, nil, {
                    style = Styles.theme_names()[index],
                })
            end
        end,
    },
    {
        visible = function() return Settings.active_style_index == 0 end,
        text = function() return Locales.msg.SETTINGS_VISUALS_DARK_STYLE end,
        func = function(rect)
            local index, meta = ugui.combobox({
                uid = UID.DarkStyle,
                rectangle = rect,
                items = Styles.theme_names(),
                selected_index = Settings.dark_style_index,
            })
            if meta.signal_change == ugui.signal_change_states.ended then
                action.invoke(ACTION_SETTINGS_SET_DARK_STYLE, nil, nil, {
                    style = Styles.theme_names()[index],
                })
            end
        end,
    },
    {
        text = function() return Locales.msg.SETTINGS_VISUALS_LOCALE end,
        func = function(rect)
            local new_locale_index, meta = ugui.combobox({
                uid = UID.Locale,
                rectangle = rect,
                items = Locales.names(),
                selected_index = Settings.locale_index,
            })
            if meta.signal_change == ugui.signal_change_states.ended then
                action.invoke(ACTION_SETTINGS_SET_LANGUAGE, nil, nil, {
                    language = Locales.names()[new_locale_index],
                })
            end
        end,
    },
    {
        text = function() return Locales.msg.SETTINGS_VISUALS_ANIMATIONS end,
        func = function(rect)
            local modes = { 'system', 'enabled', 'fast', 'disabled' }
            local selected_index = 1
            for i, mode in ipairs(modes) do
                if Settings.animations == mode then
                    selected_index = i
                    break
                end
            end
            local index, meta = ugui.combobox({
                uid = UID.Animations,
                rectangle = rect,
                items = {
                    Locales.msg.SETTINGS_VISUALS_ANIMATIONS_SYSTEM,
                    Locales.msg.SETTINGS_VISUALS_ANIMATIONS_ENABLED,
                    Locales.msg.SETTINGS_VISUALS_ANIMATIONS_FAST,
                    Locales.msg.SETTINGS_VISUALS_ANIMATIONS_DISABLED,
                },
                selected_index = selected_index,
            })
            if meta.signal_change == ugui.signal_change_states.ended then
                action.invoke(ACTION_SETTINGS_SET_ANIMATIONS, nil, nil, { animations = modes[index] })
            end
        end,
    },
    {
        text = function() return Locales.msg.SETTINGS_VISUALS_NOTIFICATIONS end,
        func = function(rect)
            local notification_styles = {
                Locales.msg.SETTINGS_VISUALS_NOTIFICATIONS_BUBBLE,
                Locales.msg.SETTINGS_VISUALS_NOTIFICATIONS_CONSOLE,
            }

            local _, meta = ugui.carrousel_button({
                uid = UID.NotificationStyle,
                rectangle = rect,
                items = notification_styles,
                selected_index = Settings.notification_style,
                tooltip = Locales.msg.SETTINGS_VISUALS_NOTIFICATIONS_TOOLTIP,
            })

            if meta.signal_change == ugui.signal_change_states.started then
                action.invoke(ACTION_SETTINGS_TOGGLE_CONSOLE_NOTIFICATIONS)
            end
        end,
    },
    {
        text = function() return Locales.msg.SETTINGS_VISUALS_FF_FPS end,
        func = function(rect)
            local value, meta = ugui.numberbox({
                uid = UID.RepaintThrottle,
                rectangle = rect,
                tooltip = Locales.msg.SETTINGS_VISUALS_FF_FPS_TOOLTIP,
                value = Settings.ff_fps,
                places = 2,
            })
            local new_ff_fps = math.max(1, math.abs(value))
            if meta.signal_change == ugui.signal_change_states.started or
                meta.signal_change == ugui.signal_change_states.ongoing then
                action.invoke(ACTION_SETTINGS_SET_FF_FPS, nil, nil, {fps = tostring(new_ff_fps)})
            end
        end,
    },
}

local interaction_items = {
    {
        show_label = false,
        control_width = 7.5,
        text = function() return Locales.msg.SETTINGS_INTERACTION_MANUAL_ON_JOYSTICK_INTERACT end,
        func = function(rect)
            local _, meta = ugui.toggle_button({
                uid = UID.EnableManualOnJoystickInteract,
                rectangle = rect,
                is_checked = Settings.enable_manual_on_joystick_interact,
                text = Locales.msg.SETTINGS_INTERACTION_MANUAL_ON_JOYSTICK_INTERACT,
                tooltip = Locales.msg.SETTINGS_INTERACTION_MANUAL_ON_JOYSTICK_INTERACT_TOOLTIP,
            })
            if meta.signal_change == ugui.signal_change_states.started then
                action.invoke(ACTION_SETTINGS_TOGGLE_MANUAL_ON_JOYSTICK)
            end
        end,
    },
    {
        show_label = false,
        control_width = 7.5,
        text = function() return Locales.msg.SETTINGS_INTERACTION_LOCK_HOTKEYS_WHEN_CONTROL_ACTIVE end,
        func = function(rect)
            local _, meta = ugui.toggle_button({
                uid = UID.LockHotkeysWhenControlActive,
                rectangle = rect,
                is_checked = Settings.lock_hotkeys_when_control_active,
                text = Locales.msg.SETTINGS_INTERACTION_LOCK_HOTKEYS_WHEN_CONTROL_ACTIVE,
                tooltip = Locales.msg.SETTINGS_INTERACTION_LOCK_HOTKEYS_WHEN_CONTROL_ACTIVE_TOOLTIP,
            })
            if meta.signal_change == ugui.signal_change_states.started then
                action.invoke(ACTION_SETTINGS_TOGGLE_LOCK_HOTKEYS)
            end
        end,
    },
}

local function draw_setting_item(item, y, label_uid)
    if item.visible and not item.visible() then
        return y
    end

    local theme = Styles.theme()
    local foreground_color = Drawing.foreground_color()

    local control_width = item.control_width or 4
    local control_height = item.control_height or 1

    if item.show_label ~= false then
        local control_x = 7.5 - control_width

        ugui.label({
            uid = label_uid,
            rectangle = grid_rect(0, y, control_x, control_height),
            text = item.text(),
            color = foreground_color,
            font_size = theme.font_size * 1.1,
            font_name = theme.font_name,
            align_x = BreitbandGraphics.alignment.start,
            align_y = BreitbandGraphics.alignment.center,
            fit = true
        })

        item.func(grid_rect(control_x, y, control_width, control_height))
        return y + (item.row_height or 1.25)
    end

    item.func(grid_rect(0, y, control_width, control_height))
    return y + (item.row_height or 1.25)
end

local function draw_group(group, y, content_uid)
    local theme = Styles.theme()
    local foreground_color = Drawing.foreground_color()
    local label_text = group.text()
    local label_font_size = theme.font_size * 1.1
    local label_rectangle = grid_rect(1.1, y, 6.4, 1)

    ugui.label({
        uid = group.label_uid,
        rectangle = label_rectangle,
        text = label_text,
        color = foreground_color,
        font_size = label_font_size,
        font_name = theme.font_name,
        align_x = ugui.alignment.start,
        align_y = ugui.alignment.center,
        styler_mixin = { is_bold = true },
    })

    local label_width = painter.measure_text(label_text, {
        family = theme.font_name,
        size = label_font_size,
    }).w
    local separator_x = label_rectangle.x + label_width + Settings.grid_gap * 2
    local separator_end_x = label_rectangle.x + label_rectangle.width
    if separator_x < separator_end_x then
        local separator_y = label_rectangle.y + label_rectangle.height / 2
        local from = Drawing.map_point({ x = separator_x, y = separator_y })
        local to = Drawing.map_point({ x = separator_end_x, y = separator_y })
        local separator_color = {
            r = foreground_color.r / 255,
            g = foreground_color.g / 255,
            b = foreground_color.b / 255,
            a = 0.3,
        }

        local p = painter.current()
        p:begin_path()
        p:line(from.x, from.y, to.x, to.y)
        p:stroke(separator_color, { width = 1 })
    end

    local expanded = Settings[group.expanded_setting]
    local new_expanded = ugui.toggle_button({
        uid = group.uid,
        rectangle = grid_rect(0, y, 1, 1),
        text = expanded and '[icon:arrow_down]' or '[icon:arrow_right]',
        is_checked = expanded,
        styler_mixin = { icon_size = 14 },
    })
    Settings[group.expanded_setting] = new_expanded

    y = y + 1.1
    if new_expanded then
        ugui.panel({
            uid = content_uid,
            rectangle = { x = 0, y = 0, width = Drawing.size.width, height = Drawing.size.height },
            in_transition = ugui.transition.fly({ x = -5, y = 0, duration = Settings.animations == 'fast' and 0.1 or nil }),
            out_transition = ugui.transition.fly({ x = 5, y = 0, duration = Settings.animations == 'fast' and 0.1 or nil }),
        }, function()
            for item_index = 1, #group.items, 1 do
                y = draw_setting_item(group.items[item_index], y, group.item_label_uid_base + item_index - 1)
            end
        end)
        return y + 0.3
    end
    return y
end

local selected_var_index = 1

local varwatch_items = {
    {
        show_label = false,
        control_width = 7.5,
        control_height = 9,
        row_height = 9.25,
        text = function() return '' end,
        func = function(rect)
            local row = Settings.grid_size
            local list_rectangle = {
                x = rect.x,
                y = rect.y,
                width = rect.width,
                height = row * 8,
            }

            selected_var_index = ugui.listbox({
                uid = UID.SelectedVar,
                rectangle = list_rectangle,
                selected_index = selected_var_index,
                items = lualinq.select(Settings.variables, function(x)
                    if not x.visible then
                        return x.identifier .. ' ' .. Locales.msg.SETTINGS_VARWATCH_DISABLED
                    end
                    return x.identifier
                end),
            })

            local button_size = row * 0.8
            local button_gap = row * 0.1
            local button_y = rect.y + row * 8 + (row - button_size) / 2
            if ugui.button({
                    uid = UID.MoveVarUp,
                    is_enabled = selected_var_index > 1,
                    rectangle = { x = rect.x, y = button_y, width = button_size, height = button_size },
                    text = '[icon:arrow_up]',
                }) then
                swap(Settings.variables, selected_var_index, selected_var_index - 1)
                selected_var_index = selected_var_index - 1
            end

            if ugui.button({
                    uid = UID.MoveVarDown,
                    is_enabled = selected_var_index < #Settings.variables,
                    rectangle = { x = rect.x + button_size + button_gap, y = button_y, width = button_size, height = button_size },
                    text = '[icon:arrow_down]',
                }) then
                swap(Settings.variables, selected_var_index, selected_var_index + 1)
                selected_var_index = selected_var_index + 1
            end

            Settings.variables[selected_var_index].visible = not ugui.toggle_button({
                uid = UID.HideVar,
                rectangle = { x = rect.x + (button_size + button_gap) * 2, y = button_y, width = button_size * 2, height = button_size },
                text = Locales.msg.SETTINGS_VARWATCH_HIDE,
                is_checked = not Settings.variables[selected_var_index].visible,
            })
        end,
    },
    {
        text = function() return Locales.msg.SETTINGS_VARWATCH_ANGLE_FORMAT end,
        func = function(rect)
            local formats = {
                Locales.msg.SETTINGS_VARWATCH_ANGLE_FORMAT_SHORT,
                Locales.msg.SETTINGS_VARWATCH_ANGLE_FORMAT_DEGREE,
                Locales.msg.SETTINGS_VARWATCH_ANGLE_FORMAT_HAU,
            }
            local new_format_index, meta = ugui.carrousel_button({
                uid = UID.AngleFormat,
                rectangle = rect,
                items = formats,
                selected_index = Settings.format_angles_hau and 3 or Settings.format_angles_degrees and 2 or 1,
                tooltip = Locales.msg.SETTINGS_VARWATCH_ANGLE_FORMAT_TOOLTIP,
            })
            if meta.signal_change == ugui.signal_change_states.started then
                action.invoke(ACTION_SETTINGS_SET_ANGLE_FORMAT, nil, nil, {
                    format = formats[new_format_index],
                })
            end
        end,
    },
    {
        text = function() return Locales.msg.SETTINGS_VARWATCH_DECIMAL_POINTS end,
        func = function(rect)
            local value, meta = ugui.numberbox({
                uid = UID.DecimalPlaces,
                rectangle = rect,
                value = Settings.format_decimal_points,
                places = 1,
                tooltip = Locales.msg.SETTINGS_VARWATCH_DECIMAL_POINTS_TOOLTIP,
            })
            local new_decimal_points = math.abs(value)
            if meta.signal_change == ugui.signal_change_states.started or
                meta.signal_change == ugui.signal_change_states.ongoing then
                action.invoke(ACTION_SETTINGS_SET_DECIMAL_POINTS, nil, nil, {
                    points = tostring(new_decimal_points),
                })
            end
        end,
    },
}

local memory_items = {
    {
        show_label = false,
        text = function() return Locales.msg.SETTINGS_MEMORY_FILE_SELECT end,
        func = function(rect)
            if ugui.button({
                    uid = UID.LoadMapFile,
                    rectangle = rect,
                    text = Locales.msg.SETTINGS_MEMORY_FILE_SELECT,
                    tooltip = Locales.msg.SETTINGS_MEMORY_FILE_SELECT_TOOLTIP,
                }) then
                action.invoke(ACTION_SETTINGS_SELECT_MAP_FILE)
            end
        end,
    },
    {
        text = function() return Locales.msg.SETTINGS_MEMORY_REGION end,
        func = function(rect)
            local region_names = lualinq.select(Addresses, function(addr) return addr.name() end)
            local new_region_index, meta = ugui.combobox({
                uid = UID.Region,
                rectangle = rect,
                items = region_names,
                selected_index = Settings.address_source_index,
                tooltip = Locales.msg.SETTINGS_MEMORY_REGION_TOOLTIP,
            })
            if meta.signal_change == ugui.signal_change_states.ended then
                action.invoke(ACTION_SETTINGS_SET_REGION, nil, nil, {
                    region = region_names[new_region_index],
                })
            end
        end,
    },
    {
        show_label = false,
        text = function() return Locales.msg.SETTINGS_MEMORY_DETECT_NOW end,
        func = function(rect)
            if ugui.button({
                    uid = UID.AutoDetect,
                    rectangle = rect,
                    text = Locales.msg.SETTINGS_MEMORY_DETECT_NOW,
                    tooltip = Locales.msg.SETTINGS_MEMORY_DETECT_NOW_TOOLTIP,
                }) then
                action.invoke(ACTION_SETTINGS_AUTODETECT_NOW)
            end
        end,
    },
    {
        show_label = false,
        text = function() return Locales.msg.SETTINGS_MEMORY_DETECT_ON_START end,
        func = function(rect)
            local _, meta = ugui.toggle_button({
                uid = UID.DetectOnStart,
                rectangle = rect,
                text = Locales.msg.SETTINGS_MEMORY_DETECT_ON_START,
                is_checked = Settings.autodetect_address,
                tooltip = Locales.msg.SETTINGS_MEMORY_DETECT_ON_START_TOOLTIP,
            })
            if meta.signal_change == ugui.signal_change_states.started then
                action.invoke(ACTION_SETTINGS_TOGGLE_AUTODETECT)
            end
        end,
    },
}

local groups = {
    {
        uid = UID.VisualGroup,
        label_uid = UID.VisualGroupLabel,
        item_label_uid_base = UID.VisualItemLabelBase,
        text = function() return Locales.msg.SETTINGS_VISUALS_TAB_NAME end,
        items = visual_items,
        expanded_setting = 'settings_visuals_expanded',
    },
    {
        uid = UID.InteractionGroup,
        label_uid = UID.InteractionGroupLabel,
        item_label_uid_base = UID.InteractionItemLabelBase,
        text = function() return Locales.msg.SETTINGS_INTERACTION_TAB_NAME end,
        items = interaction_items,
        expanded_setting = 'settings_interaction_expanded',
    },
    {
        uid = UID.MemoryGroup,
        label_uid = UID.MemoryGroupLabel,
        item_label_uid_base = UID.MemoryItemLabelBase,
        text = function() return Locales.msg.SETTINGS_MEMORY_TAB_NAME end,
        items = memory_items,
        expanded_setting = 'settings_memory_expanded',
    },
    {
        uid = UID.VarWatchGroup,
        label_uid = UID.VarWatchGroupLabel,
        item_label_uid_base = UID.VarWatchItemLabelBase,
        text = function() return Locales.msg.SETTINGS_VARWATCH_TAB_NAME end,
        items = varwatch_items,
        expanded_setting = 'settings_varwatch_expanded',
    },
}

local function draw_groups()
    local y = 0.2
    for i = 1, #groups, 1 do
        y = draw_group(groups[i], y, UID.GroupContentPanels + i - 1)
    end
    content_height = y
end

return {
    name = function() return Locales.msg.SETTINGS_TAB_NAME end,
    draw = function()
        local scrollbar_rectangle = grid_rect(7.5, 0, 0.5, VIEWPORT_HEIGHT)
        if Settings.navbar_visible then
            scrollbar_rectangle.height = grid_rect(0, 16, 0, 0).y - scrollbar_rectangle.y
        else
            scrollbar_rectangle.height = ugui.internal.environment.window_size.y - scrollbar_rectangle.y
        end
        scrollbar_rectangle.height = scrollbar_rectangle.height - 4
        local content_rectangle = grid_rect(0, 0, 7.5, VIEWPORT_HEIGHT)
        local cell_height = Settings.grid_size
        local max_scroll = math.max(0, (content_height - VIEWPORT_HEIGHT) * cell_height)

        if can_scroll() then
            if ugui.internal.is_mouse_wheel_up() then
                Settings.settings_scroll_offset = math.max(0, Settings.settings_scroll_offset - cell_height * 3)
            elseif ugui.internal.is_mouse_wheel_down() then
                Settings.settings_scroll_offset = math.min(max_scroll,
                    Settings.settings_scroll_offset + cell_height * 3)
            end
        end

        BreitbandGraphics.push_clip(Drawing.map_rect(content_rectangle))
        Drawing.push_offset(0, -Settings.settings_scroll_offset)
        draw_groups()
        Drawing.pop_offset()
        BreitbandGraphics.pop_clip()

        max_scroll = math.max(0, (content_height - VIEWPORT_HEIGHT) * cell_height)
        if max_scroll > 0 then
            Settings.settings_scroll_offset = math.min(Settings.settings_scroll_offset, max_scroll)
            local relative_scroll = ugui.scrollbar({
                uid = UID.Scrollbar,
                rectangle = scrollbar_rectangle,
                value = Settings.settings_scroll_offset / max_scroll,
                ratio = VIEWPORT_HEIGHT / content_height,
            })
            Settings.settings_scroll_offset = relative_scroll * max_scroll
        else
            Settings.settings_scroll_offset = 0
        end

        if Settings.navbar_visible then
            local cover_rectangle = grid_rect(0, 16, 8, 30)
            cover_rectangle.x = cover_rectangle.x - 1

            -- HACK: Block hittesting with a dummy panel below the navbar because the controls scroll under it
            ugui.panel({
                uid = UID.HittestBlockHackPanel,
                rectangle = cover_rectangle,
                fill = Styles.theme().background_color,
                hittestable = true
            })
        end
    end,
}
