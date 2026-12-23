local cli = require("@batteries/cli")

local addBatchOptions = require("@root/arguments/addBatchOptions")
local context = require("@root/context")
local isBatchEdit = require("@root/edits/isBatchEdit")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")
local runBatchEdit = require("@root/edits/runBatchEdit")

local removeItem = orionCanvas.removeItem
local resolveId = orionCanvas.resolveId
local runTransaction = orionStorage.runTransaction

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Remove items. Removing a note reconnects the links that ran through it",
	mcp = { annotations = { destructiveHint = true } },
	define = function(parser: cli.Parser)
		addBatchOptions(parser, "Item ids or selectors")
		parser:add("reconnect", "flag", {
			help = "Also reconnect cards with at most one incoming and one outgoing link; "
				.. "every selected card must qualify",
		})
	end,

	run = function(parser: cli.Parser, options: Context)
		if isBatchEdit(parser) then
			runBatchEdit(parser, options, "remove")
			return
		end

		local id: string

		runTransaction(options.dir, function(doc)
			id = resolveId(doc, parser:variadics()[1])
			removeItem(doc, id)
		end)

		options.write(`Removed {id}`)
	end,
}

return table.freeze(command)
