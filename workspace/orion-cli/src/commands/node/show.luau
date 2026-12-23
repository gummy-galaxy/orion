local cli = require("@batteries/cli")
local json = require("@std/json")

local addIdPositional = require("@root/arguments/addIdPositional")
local context = require("@root/context")
local getRequired = require("@root/arguments/getRequired")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")

local derive = orionCanvas.derive
local getItem = orionCanvas.getItem
local loadDoc = orionStorage.loadDoc
local render = orionCanvas.render
local resolveId = orionCanvas.resolveId

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Show one item or group",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		addIdPositional(parser, "id")
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local doc = loadDoc(options.dir)
		local item = getItem(doc, resolveId(doc, getRequired(parser, "id")))

		if options.asJson then
			options.write(json.serialize(render.itemJson(doc, derive(doc, options.now()), item), true))
		else
			options.write(render.show(doc, derive(doc, options.now()), item))
		end
	end,
}

return table.freeze(command)
