local cli = require("@batteries/cli")
local json = require("@std/json")

local context = require("@root/context")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")

local derive = orionCanvas.derive
local loadDoc = orionStorage.loadDoc
local readFocus = orionStorage.readFocus
local renderFocus = orionCanvas.renderFocus

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Show the group open in the app and what's selected",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		parser:add("json", "flag", { help = "Print JSON" })
	end,
	run = function(_parser: cli.Parser, options: Context)
		local doc = loadDoc(options.dir)
		local report = readFocus(options.dir)
		local derived = derive(doc, options.now())
		if options.asJson then
			options.write(json.serialize(renderFocus.serialize(doc, derived, report), true))
		else
			options.write(renderFocus.format(doc, derived, report))
		end
	end,
}

return table.freeze(command)
