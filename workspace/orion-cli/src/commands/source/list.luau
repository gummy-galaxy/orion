local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionSources = require("@workspace/orion-sources/src")
local OrionStorage = require("@workspace/orion-storage/src")
local context = require("@root/context")

local getJson = OrionSources.getSourcesJson
local loadDoc = OrionStorage.loadDoc
local readSourceCommands = OrionSources.readSourceCommands

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "List configured sources",
	mcp = { annotations = { readOnlyHint = true } },
	define = function(parser: cli.Parser)
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local values =
			getJson(loadDoc(options.dir).settings.sources, readSourceCommands(options.root, options.workspace))

		if parser:has("json") then
			options.write(json.serialize(values, true))
			return
		end

		local lines: { string } = {}

		for _, value in values do
			local source = json.asObject(value)

			if source then
				table.insert(lines, `{source.id}  {source.kind}`)
			end
		end

		options.write(if #lines > 0 then table.concat(lines, "\n") else "No sources configured.")
	end,
}

return table.freeze(command)
