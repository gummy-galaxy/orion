local isGroup = require("@root/groups/isGroup")
local orionCommon = require("@workspace/orion-common/src")

type Doc = orionCommon.Doc
type Item = orionCommon.Item

-- Everything inside a group at any depth, parents before their children.
local function getContents(doc: Doc, id: string): { Item }
	local contents: { Item } = {}
	local parents = { id }
	local index = 1

	while index <= #parents do
		for _, item in doc.nodes do
			if item.parentId == parents[index] then
				table.insert(contents, item)

				if isGroup(item) then
					table.insert(parents, item.id)
				end
			end
		end

		index += 1
	end

	return contents
end

return getContents
