local findRef = require("@root/refs/findRef")
local orionCommon = require("@workspace/orion-common/src")

type Item = orionCommon.Item

export type PullRef = { owner: string, name: string, number: number, host: string? }

local function getRefFor(item: Item): PullRef?
	local ref = findRef(item, "pull")

	if not ref then
		return nil
	end

	local host, owner, name, number = ref.key:match("^([^/]+)/([^/]+)/([^/]+)#(%d+)$")

	if not owner then
		owner, name, number = ref.key:match("^([^/]+)/([^/]+)#(%d+)$")
	end

	if not owner or not name or not number then
		return nil
	end

	return {
		owner = owner,
		name = assert(name),
		number = tonumber(number) :: number,
		host = host,
	}
end

return getRefFor
