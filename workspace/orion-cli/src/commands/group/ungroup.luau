local cli = require("@batteries/cli")

local addBatchOptions = require("@root/arguments/addBatchOptions")
local context = require("@root/context")
local isBatchEdit = require("@root/edits/isBatchEdit")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")
local runBatchEdit = require("@root/edits/runBatchEdit")

local runTransaction = orionStorage.runTransaction
local ungroup = orionCanvas.ungroup

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Dissolve groups, keeping their items in place",
	mcp = {},
	define = function(parser: cli.Parser)
		addBatchOptions(parser, "Group ids or selectors")
	end,

	run = function(parser: cli.Parser, options: Context)
		if isBatchEdit(parser) then
			runBatchEdit(parser, options, "ungroup")
			return
		end

		local id = parser:variadics()[1]

		runTransaction(options.dir, function(doc)
			ungroup(doc, id)
		end)

		options.write(`Ungrouped {id}`)
	end,
}

return table.freeze(command)
