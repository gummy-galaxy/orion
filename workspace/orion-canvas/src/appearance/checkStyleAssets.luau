local orionCommon = require("@workspace/orion-common/src")

local assetExists = orionCommon.assetExists
local isAssetId = orionCommon.isAssetId

-- A cover or background that names an image must name one this workspace holds.
-- Colors and token names pass.
return function(dir: string, value: string?)
	if value and value ~= "" and isAssetId(value) then
		assert(assetExists(dir, value), `no image {value} in this canvas; add it with orion media add`)
	end
end
