local cli = require("@batteries/cli")
local json = require("@std/json")

local context = require("@root/cli/context")
local writeResult = require("@root/cli/output/writeResult")

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Print the active canvas",
	mcp = { skip = "reports the active canvas, which canvas list already marks" },
	define = function(_parser: cli.Parser) end,
	run = function(_parser: cli.Parser, options: Context)
		writeResult(options, json.object({ name = options.workspace }), options.workspace)
	end,
}

return table.freeze(command)
