local cli = require("@batteries/cli")
local json = require("@std/json")

local context = require("@root/cli/context")
local derive = require("@root/canvas/derive")
local isGroup = require("@root/canvas/groups/isGroup")
local loadDoc = require("@root/storage/canvases/loadDoc")
local renderGroup = require("@root/canvas/render/group")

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
