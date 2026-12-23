local OrionCommon = require("@workspace/orion-common/src")
local getRefs = require("@root/refs/getRefs")
local isSameRef = require("@root/refs/isSameRef")

type Item = OrionCommon.Item
type Ref = OrionCommon.Ref

-- The ref on `item` that names the same work as `ref`, by `isSameRef`.
local function findSameRef(item: Item, ref: Ref): Ref?
	for _, existing in getRefs(item) do
		if isSameRef(existing, ref) then
			return existing
		end
	end

	return nil
end

return findSameRef
