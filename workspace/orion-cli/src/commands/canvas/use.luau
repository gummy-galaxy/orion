local cli = require("@batteries/cli")
local json = require("@std/json")

local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local orionStorage = require("@workspace/orion-storage/src")
local writeResult = require("@root/output/writeResult")

local useWorkspace = orionStorage.useWorkspace

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Make a canvas the active one",
	mcp = { omit = { { option = "canvas", reason = "names the canvas it selects" } } },
	define = function(parser: cli.Parser)
		addArgument(parser, "name", "positional", { help = "Canvas name", type = "canvas" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local name = assert(parser:get("name"), "missing <name>")
		useWorkspace(options.root, name)
		writeResult(options, json.object({ name = name }), `Using canvas {name}`)
	end,
}

return table.freeze(command)
