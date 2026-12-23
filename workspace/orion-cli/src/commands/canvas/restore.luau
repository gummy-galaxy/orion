local cli = require("@batteries/cli")
local json = require("@std/json")

local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local orionStorage = require("@workspace/orion-storage/src")
local writeResult = require("@root/output/writeResult")

local restoreWorkspace = orionStorage.restoreWorkspace

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Restore an archived canvas with its data",
	mcp = { omit = { { option = "canvas", reason = "names the canvas it restores" } } },
	define = function(parser: cli.Parser)
		addArgument(parser, "name", "positional", { help = "Archived canvas name", type = "canvas" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local name = assert(parser:get("name"), "missing <name>")
		restoreWorkspace(options.root, name)
		writeResult(options, json.object({ name = name }), `Restored canvas {name}`)
	end,
}

return table.freeze(command)
