local cli = require("@batteries/cli")
local json = require("@std/json")

local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local orionStorage = require("@workspace/orion-storage/src")
local writeResult = require("@root/output/writeResult")

local renameWorkspace = orionStorage.renameWorkspace

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Change a canvas's display label",
	mcp = { omit = { { option = "canvas", reason = "names the canvas it renames" } } },
	define = function(parser: cli.Parser)
		addArgument(parser, "name", "positional", { help = "Canvas name", type = "canvas" })
		parser:add("label", "positional", { help = "New display label" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local name = assert(parser:get("name"), "missing <name>")
		local label = assert(parser:get("label"), "missing <label>")
		renameWorkspace(options.root, name, label)
		writeResult(options, json.object({ name = name, label = label }), `Renamed canvas {name} to {label}`)
	end,
}

return table.freeze(command)
