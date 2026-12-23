local cli = require("@batteries/cli")

local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local runSubcommand = require("@root/runSubcommand")
local start = require("@root/commands/mcp/start")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = { start = start }

local command: Command = {
	help = "Agent tools over MCP",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "start" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
