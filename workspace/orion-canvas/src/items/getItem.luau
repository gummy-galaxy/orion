local findItem = require("@root/items/findItem")
local orionCommon = require("@workspace/orion-common/src")

local raiseFailure = orionCommon.raiseFailure

type Doc = orionCommon.Doc
type Item = orionCommon.Item

local function getItem(doc: Doc, id: string): Item
	local item = findItem(doc, id)

	if not item then
		raiseFailure("missing-item", `no item or group with id "{id}"`)
	end

	return item :: Item
end

return getItem
