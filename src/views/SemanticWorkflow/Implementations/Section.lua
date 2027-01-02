--
-- Copyright (c) 2027, Mupen64 Organization (https://mupen64.com)
--
-- SPDX-License-Identifier: GPL-3.0-or-later
--

---@type Section
---@diagnostic disable-next-line:assign-type-mismatch
local __impl = __impl

---@type SectionInputs
local SectionInputs = dofile(Redux.VIEWS_PATH .. 'SemanticWorkflow/Definitions/SectionInputs.lua')

function __impl.new(name)
    local tmp = {}
    CloneInto(tmp, Joypad.input)
    return {
        inputs = { SectionInputs.new() },
        collapsed = false,
        name = name
    }
end
