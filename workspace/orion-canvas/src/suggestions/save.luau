local OrionCommon = require("@workspace/orion-common/src")
local convertToJson = require("@root/suggestions/convertToJson")
local suggestTypes = require("@root/suggestions/types")

type Doc = OrionCommon.Doc
type Result = suggestTypes.Result

local function save(doc: Doc, result: Result)
	doc.suggestions = convertToJson(result)
end

return save
