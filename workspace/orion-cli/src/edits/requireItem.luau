local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")

local getItem = OrionCanvas.getItem
local isGroup = OrionCanvas.isGroup

type Doc = OrionCommon.Doc

-- Card commands take items and group commands take groups. Each names the other
-- when it gets the wrong one.
local function requireItem(doc: Doc, id: string)
	assert(not isGroup(getItem(doc, id)), `"{id}" is a group; use orion group set`)
end

return requireItem
