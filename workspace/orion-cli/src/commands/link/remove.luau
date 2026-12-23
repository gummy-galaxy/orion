local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local addIdPositional = require("@root/arguments/addIdPositional")
local context = require("@root/context")
local getRequired = require("@root/arguments/getRequired")
local writeResult = require("@root/output/writeResult")

local resolveId = OrionCanvas.resolveId
local runTransaction = OrionStorage.runTransaction
local unlinkItems = OrionCanvas.unlinkItems

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Remove the link between two items",
	mcp = {},
	define = function(parser: cli.Parser)
		addIdPositional(parser, "from")
		addIdPositional(parser, "to")
	end,

	run = function(parser: cli.Parser, options: Context)
		local from, to = getRequired(parser, "from"), getRequired(parser, "to")

		local doc = runTransaction(options.dir, function(current)
			from, to = resolveId(current, from), resolveId(current, to)
			unlinkItems(current, from, to)
		end)

		writeResult(
			options,
			json.object({ revision = doc.revision, from = from, to = to }),
			`Removed the link from {from} to {to}`
		)
	end,
}

return table.freeze(command)
