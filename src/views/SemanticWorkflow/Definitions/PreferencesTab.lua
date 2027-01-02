--
-- Copyright (c) 2027, Mupen64 Organization (https://mupen64.com)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

---@class PreferencesTab : Tab The preferences tab. May be removed in the future.
local cls_preferences_tab = {}

__impl = cls_preferences_tab
dofile(Redux.VIEWS_PATH .. 'SemanticWorkflow/Implementations/PreferencesTab.lua')
__impl = nil

return cls_preferences_tab
