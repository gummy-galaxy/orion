local json = require("@std/json")

local encodeDocObject = require("@root/files/encodeDocObject")
local orionCommon = require("@workspace/orion-common/src")

type Doc = orionCommon.Doc

-- The data file's text for a document.
local function encodeDoc(doc: Doc): string
	return json.serialize(encodeDocObject(doc), true)
end

return encodeDoc
