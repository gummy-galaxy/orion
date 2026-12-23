local cli = require("@batteries/cli")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local addBatchOptions = require("@root/arguments/addBatchOptions")
local context = require("@root/context")
local isBatchEdit = require("@root/edits/isBatchEdit")
local runBatchEdit = require("@root/edits/runBatchEdit")

local runTransaction = OrionStorage.runTransaction
local ungroup = OrionCanvas.ungroup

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
