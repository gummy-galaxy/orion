local OrionCommon = require("@workspace/orion-common/src")
local queryItems = require("@root/query/queryItems")

type Doc = OrionCommon.Doc
type Item = OrionCommon.Item

local function selectItems(doc: Doc, expression: string, includeDone: boolean, now: string?): { Item }
	return queryItems(doc, { where = expression, includeDone = includeDone, now = now }).items
end

return selectItems
