local OrionCommon = require("@workspace/orion-common/src")
local graphTypes = require("@root/types")
local isComponent = require("@root/items/isComponent")

type Item = OrionCommon.Item
type ItemFields = graphTypes.ItemFields

-- Sets or clears (with an empty value) a component's shape and color.
local function setLook(item: Item, fields: ItemFields)
	if fields.shape then
		assert(isComponent(item), "only components take a shape")
		item.data.shape = if fields.shape == "" then nil else fields.shape
	end

	if fields.color then
		assert(isComponent(item), "only components and groups take a color")
		item.data.color = if fields.color == "" then nil else fields.color
	end
end

return setLook
