local orionCommon = require("@workspace/orion-common/src")

type Doc = orionCommon.Doc

local function unlinkItems(doc: Doc, from: string, to: string)
	local before = #doc.links

	for index = #doc.links, 1, -1 do
		local link = doc.links[index]

		if link.from == from and link.to == to then
			table.remove(doc.links, index)
		end
	end

	assert(#doc.links < before, `no link from "{from}" to "{to}"`)
end

return unlinkItems
