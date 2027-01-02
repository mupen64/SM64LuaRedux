--
-- Copyright (c) 2027, Mupen64 Organization (https://mupen64.com)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

---@class ProjectTab : Tab The project tab.
local cls_project_tab = {}

__impl = cls_project_tab
dofile(Redux.VIEWS_PATH .. 'SemanticWorkflow/Implementations/ProjectTab.lua')
__impl = nil

return cls_project_tab
