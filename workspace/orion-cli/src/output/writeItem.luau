local json = require("@std/json")

local context = require("@root/context")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local derive = orionCanvas.derive
local getLabel = orionCanvas.getLabel
local render = orionCanvas.render

type Context = context.Context
type Doc = orionCommon.Doc
type Item = orionCommon.Item

-- Reports the item a command added or changed, with the revision it made, as
-- JSON or as one line led by the verb.
local function writeItem(options: Context, doc: Doc, item: Item, verb: string)
	if options.asJson then
		local value = json.object({
			revision = doc.revision,
			item = render.itemJson(doc, derive(doc, options.now()), item),
		})
		options.write(json.serialize(value, true))
	else
		options.write(`{verb} {item.id} · {getLabel(item)}`)
	end
end

return writeItem
