local OrionCommon = require("@workspace/orion-common/src")
local getRefs = require("@root/refs/getRefs")

type Item = OrionCommon.Item
type Ref = OrionCommon.Ref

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
