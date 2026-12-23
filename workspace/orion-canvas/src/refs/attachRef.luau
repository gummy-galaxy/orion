local findRepository = require("@root/refs/findRepository")
local getItem = require("@root/items/getItem")
local identifyRef = require("@root/refs/identifyRef")
local isGroup = require("@root/groups/isGroup")
local orionCommon = require("@workspace/orion-common/src")
local refreshItemKind = require("@root/items/refreshItemKind")
local setRef = require("@root/refs/setRef")

type Doc = orionCommon.Doc
type Item = orionCommon.Item

-- Attaches outside work to an item. The repository fills in only when the item
-- has none yet.
local function attachRef(doc: Doc, id: string, resolved: orionCommon.ResolvedRef): Item
	local item = getItem(doc, id)
	assert(not isGroup(item), "groups don't take refs; attach it to an item")
	setRef(item, identifyRef(doc, resolved.ref))
	local found = if resolved.repo then findRepository(doc, resolved.repo) else nil

	if resolved.repo and item.data.repo == nil then
		item.data.repo = if found then found.name else resolved.repo
	end

	refreshItemKind(item)
	return item
end

return attachRef
