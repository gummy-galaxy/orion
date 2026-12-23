local cli = require("@batteries/cli")
local json = require("@std/json")

local context = require("@root/cli/context")
local writeResult = require("@root/cli/output/writeResult")

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Print where this canvas keeps its data",
	mcp = { skip = "reports the local data folder, which tools have no use for" },
	define = function(_parser: cli.Parser) end,

	run = function(_parser: cli.Parser, options: Context)
		writeResult(options, json.object({ path = options.dir }), options.dir)
	end,
}

return table.freeze(command)
