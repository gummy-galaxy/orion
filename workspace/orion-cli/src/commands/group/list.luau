local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local context = require("@root/context")

local derive = OrionCanvas.derive
local isGroup = OrionCanvas.isGroup
local loadDoc = OrionStorage.loadDoc
local renderGroup = OrionCanvas.renderGroup

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "List groups with their progress",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(_parser: cli.Parser, options: Context)
		local doc = loadDoc(options.dir)
		local derived = derive(doc, options.now())
		local values: json.Array = {}
		local lines = {}

		for _, group in doc.nodes do
			if isGroup(group) then
				table.insert(values, renderGroup.serialize(derived, group))
				table.insert(lines, `{group.id}  {renderGroup.formatLine(derived, group)}`)
			end
		end

		options.write(if options.asJson then json.serialize(values, true) else table.concat(lines, "\n"))
	end,
}

return table.freeze(command)
