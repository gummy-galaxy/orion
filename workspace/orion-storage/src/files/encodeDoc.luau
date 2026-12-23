local json = require("@std/json")

local OrionCommon = require("@workspace/orion-common/src")
local encodeDocObject = require("@root/files/encodeDocObject")

type Doc = OrionCommon.Doc

-- The data file's text for a document.
local function encodeDoc(doc: Doc): string
	return json.serialize(encodeDocObject(doc), true)
end

return encodeDoc
