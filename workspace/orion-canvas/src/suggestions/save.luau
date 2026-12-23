local convertToJson = require("@root/suggestions/convertToJson")
local orionCommon = require("@workspace/orion-common/src")
local suggestTypes = require("@root/suggestions/types")

type Doc = orionCommon.Doc
type Result = suggestTypes.Result

local function save(doc: Doc, result: Result)
	doc.suggestions = convertToJson(result)
end

return save
