local cli = require("@batteries/cli")
local json = require("@std/json")

local context = require("@root/context")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")
local writeResult = require("@root/output/writeResult")

local change = orionCanvas.changeSuggestion
local runTransaction = orionStorage.runTransaction

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Apply group suggestions",
	mcp = {},
	define = function(parser: cli.Parser)
		parser:add("ids", "variadic", { help = "Suggestion ids" })
		parser:add("all", "flag", { help = "Apply every suggestion" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local changed: { string } = {}
		local doc = runTransaction(options.dir, function(current)
			changed = change(current, "apply", parser:variadics(), parser:has("all"))
		end)

		writeResult(
			options,
			json.object({ revision = doc.revision, ids = changed }),
			`Applied {#changed} suggestions: {table.concat(changed, ", ")}`
		)
	end,
}

return table.freeze(command)
