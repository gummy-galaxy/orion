local OrionCommon = require("@workspace/orion-common/src")
local getItem = require("@root/items/getItem")
local isWork = require("@root/items/isWork")

local getStringField = OrionCommon.getStringField

type Doc = OrionCommon.Doc

-- Closes out a card finished in the app, so it lands its Done stamp at once
-- instead of waiting. Unlike closeChain, the waiting cards chained to it keep
-- waiting. markCelebrations reads `celebrate = false` as closed out and drops
-- it.
local function closeOut(doc: Doc, id: string)
	local item = getItem(doc, id)
	assert(isWork(item), `"{id}" isn't a work item, so it has nothing to close out`)
	assert(getStringField(item.data.status) == "done", `"{id}" isn't done yet; finish it before closing it out`)

	item.data.celebrate = false
end

return closeOut
