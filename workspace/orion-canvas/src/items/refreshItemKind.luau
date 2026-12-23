local chooseItemKind = require("@root/items/chooseItemKind")
local findRef = require("@root/refs/findRef")
local isComponent = require("@root/items/isComponent")
local isGate = require("@root/items/isGate")
local isNote = require("@root/items/isNote")
local orionCommon = require("@workspace/orion-common/src")

local getStringField = orionCommon.getStringField

type Item = orionCommon.Item

-- Recomputes an item's kind from its repository, pull request, and gate status
-- after its refs change.
local function refreshItemKind(item: Item)
	if isNote(item) or isComponent(item) then
		return
	end

	local kind = if isGate(item) then "gate" else nil
	item.data.itemKind = chooseItemKind(getStringField(item.data.repo), if findRef(item, "pull") then 1 else nil, kind)
end

return refreshItemKind
