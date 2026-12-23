local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionStorage = require("@workspace/orion-storage/src")
local context = require("@root/context")

local convertToJson = OrionCanvas.convertSuggestionsToJson
local getStored = OrionCanvas.getStoredSuggestions
local loadDoc = OrionStorage.loadDoc

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "List the stored group suggestions",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(_parser: cli.Parser, options: Context)
		local result = getStored(loadDoc(options.dir))

		if options.asJson then
			options.write(json.serialize(convertToJson(result), true))
		else
			local lines: { string } = {}

			for _, group in result.groups do
				table.insert(
					lines,
					`{group.id}  {group.title}  [{table.concat(group.members, ", ")}] — {group.reason}`
				)
			end

			options.write(if #lines > 0 then table.concat(lines, "\n") else "No group suggestions.")
		end
	end,
}

return table.freeze(command)
