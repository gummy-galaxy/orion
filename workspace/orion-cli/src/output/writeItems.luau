local json = require("@std/json")

local context = require("@root/context")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local render = orionCanvas.render

type Context = context.Context
type Doc = orionCommon.Doc
type Item = orionCommon.Item

-- Lists items as a JSON array or as the table orion card list prints.
local function writeItems(options: Context, doc: Doc, derived: orionCanvas.Derived, items: { Item })
	if options.asJson then
		local values: json.Array = {}

		for _, item in items do
			table.insert(values, render.itemJson(doc, derived, item))
		end

		options.write(json.serialize(values, true))
	else
		options.write(render.table(doc, derived, items))
	end
end

return writeItems
