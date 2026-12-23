local cli = require("@batteries/cli")

local backups = require("@root/commands/backup/backups")
local context = require("@root/context")
local defineSubcommands = require("@root/defineSubcommands")
local restore = require("@root/commands/backup/restore")
local runSubcommand = require("@root/runSubcommand")

type Context = context.Context
type Command = context.Command

local COMMANDS: { [string]: Command } = { list = backups, restore = restore }

local command: Command = {
	help = "Saved revisions of a canvas",
	define = function(parser: cli.Parser)
		defineSubcommands(parser, COMMANDS, { "list", "restore" })
	end,

	run = function(parser: cli.Parser, options: Context)
		runSubcommand(parser, COMMANDS, options)
	end,
}

return table.freeze(command)
