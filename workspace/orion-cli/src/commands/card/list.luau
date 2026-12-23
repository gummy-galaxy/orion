local cli = require("@batteries/cli")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local OrionStorage = require("@workspace/orion-storage/src")
local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local sortTasks = require("@root/output/sortTasks")
local writeItems = require("@root/output/writeItems")

local derive = OrionCanvas.derive
local getAncestors = OrionCanvas.getAncestors
local getGroup = OrionCanvas.getGroup
local loadDoc = OrionStorage.loadDoc
local resolveId = OrionCanvas.resolveId

type Command = context.Command
type Context = context.Context
type Doc = OrionCommon.Doc
type Item = OrionCommon.Item

local function isInsideGroup(doc: Doc, item: Item, groupId: string): boolean
	return table.find(getAncestors(doc, item.id), groupId) ~= nil
end

local command: Command = {
	help = "List work items with their derived status",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		addArgument(parser, "group", "option", { help = "Only items inside this group", type = "id" })
		parser:add("all", "flag", { help = "Include done items" })
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local doc = loadDoc(options.dir)
		local derived = derive(doc, options.now())
		local groupId = parser:get("group")

		if groupId then
			groupId = resolveId(doc, groupId)
			getGroup(doc, groupId)
		end

		local all = parser:has("all")
		local items = sortTasks(doc, derived, function(item)
			return (all or derived.status[item.id] ~= "done") and (groupId == nil or isInsideGroup(doc, item, groupId))
		end)

		writeItems(options, doc, derived, items)
	end,
}

return table.freeze(command)
