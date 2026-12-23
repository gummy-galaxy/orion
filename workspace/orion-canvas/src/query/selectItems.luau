local orionCommon = require("@workspace/orion-common/src")
local queryItems = require("@root/query/queryItems")

type Doc = orionCommon.Doc
type Item = orionCommon.Item

local function selectItems(doc: Doc, expression: string, includeDone: boolean, now: string?): { Item }
	return queryItems(doc, { where = expression, includeDone = includeDone, now = now }).items
end

return selectItems
