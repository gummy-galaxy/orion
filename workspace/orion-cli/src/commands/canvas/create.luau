local cli = require("@batteries/cli")
local json = require("@std/json")

local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local orionStorage = require("@workspace/orion-storage/src")
local writeResult = require("@root/output/writeResult")

local createWorkspace = orionStorage.createWorkspace

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Create a canvas with its own data folder",
	mcp = { omit = { { option = "canvas", reason = "names the canvas it creates" } } },
	define = function(parser: cli.Parser)
		addArgument(parser, "name", "positional", {
			help = "Canvas name. Omit it to derive one from --label",
			type = "canvas",
			mcp = { required = false },
		})
		parser:add("label", "option", { help = "Display label" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local list = createWorkspace(options.root, parser:get("name"), parser:get("label"))
		local created = list.workspaces[#list.workspaces]
		writeResult(
			options,
			json.object({ name = created.name, label = created.label }),
			`Created canvas {created.name}`
		)
	end,
}

return table.freeze(command)
