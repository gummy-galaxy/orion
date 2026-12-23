local cli = require("@batteries/cli")

local addBatchOptions = require("@root/arguments/addBatchOptions")
local context = require("@root/context")
local isBatchEdit = require("@root/edits/isBatchEdit")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionStorage = require("@workspace/orion-storage/src")
local requireItem = require("@root/edits/requireItem")
local runBatchEdit = require("@root/edits/runBatchEdit")

local getItem = orionCanvas.getItem
local getLabel = orionCanvas.getLabel
local resolveId = orionCanvas.resolveId
local runTransaction = orionStorage.runTransaction
local setFields = orionCanvas.setFields

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Mark one or more items done",
	mcp = {},
	define = function(parser: cli.Parser)
		addBatchOptions(parser, "Item ids or selectors")
	end,

	run = function(parser: cli.Parser, options: Context)
		if isBatchEdit(parser) then
			runBatchEdit(parser, options, "done")
			return
		end

		local id: string
		local doc = runTransaction(options.dir, function(current)
			id = resolveId(current, parser:variadics()[1])
			requireItem(current, id)
			setFields(current, id, { status = "done" })
		end)

		options.write(`Done: {id} · {getLabel(getItem(doc, id))}`)
	end,
}

return table.freeze(command)
