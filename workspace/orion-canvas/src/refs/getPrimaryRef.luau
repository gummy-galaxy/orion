local getRefs = require("@root/refs/getRefs")
local orionCommon = require("@workspace/orion-common/src")

type Item = orionCommon.Item
type Ref = orionCommon.Ref

local function getPrimaryRef(item: Item): Ref?
	local refs = getRefs(item)

	for _, ref in refs do
		if ref.url then
			return ref
		end
	end

	return refs[1]
end

return getPrimaryRef
