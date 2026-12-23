local cli = require("@batteries/cli")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local context = require("@root/context")
local sortTasks = require("@root/output/sortTasks")
local writeItems = require("@root/output/writeItems")

local derive = OrionCanvas.derive
local isWork = OrionCanvas.isWork
local loadDoc = OrionStorage.loadDoc

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "List items that can start now, most unblocking first",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(_parser: cli.Parser, options: Context)
		local doc = loadDoc(options.dir)
		local derived = derive(doc, options.now())
		local items = sortTasks(doc, derived, function(item)
			local status = derived.status[item.id]
			return isWork(item)
				and not derived.snoozed[item.id]
				and (status == "ready" or status == "active" or status == "review")
		end)

		writeItems(options, doc, derived, items)
	end,
}

return table.freeze(command)
