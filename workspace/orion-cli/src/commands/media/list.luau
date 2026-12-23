local cli = require("@batteries/cli")
local json = require("@std/json")

local context = require("@root/context")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")

local getLabel = orionCanvas.getLabel
local loadDoc = orionStorage.loadDoc

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "List media nodes",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		parser:add("json", "flag", { help = "Print JSON" })
	end,
	run = function(parser: cli.Parser, options: Context)
		local items: json.Array = {}
		local lines: { string } = {}
		for _, item in loadDoc(options.dir).nodes do
			if item.type == "image" then
				table.insert(items, json.object({ id = item.id, label = getLabel(item), asset = item.data.asset }))
				table.insert(lines, `{item.id}  {getLabel(item)}`)
			end
		end
		options.write(
			if parser:has("json")
				then json.serialize(items, true)
				else if #lines > 0 then table.concat(lines, "\n") else "No media."
		)
	end,
}

return table.freeze(command)
