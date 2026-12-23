local cli = require("@batteries/cli")

local apply = require("@root/commands/suggestion/apply")
local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local dismiss = require("@root/commands/suggestion/dismiss")
local find = require("@root/commands/suggestion/find")
local list = require("@root/commands/suggestion/list")
local runSubcommand = require("@root/runSubcommand")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = { find = find, list = list, apply = apply, dismiss = dismiss }

local command: Command = {
	help = "Suggested groups for related cards",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "find", "list", "apply", "dismiss" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
