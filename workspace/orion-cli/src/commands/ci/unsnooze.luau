local cli = require("@batteries/cli")
local json = require("@std/json")

local OrionSources = require("@workspace/orion-sources/src")
local OrionStorage = require("@workspace/orion-storage/src")
local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local writeResult = require("@root/output/writeResult")

local changeCheckSnooze = OrionSources.changeCheckSnooze
local runTransaction = OrionStorage.runTransaction

type Command = context.Command
type Context = context.Context

local command: Command = {
	help = "Count a snoozed CI job's failures on cards again",
	mcp = {},
	define = function(parser: cli.Parser)
		parser:add("name", "positional", { help = "The job's name, as GitHub shows it" })
		addArgument(
			parser,
			"repo",
			"option",
			{ help = "Repository the job runs in, as owner/name (required)", mcp = { required = true } }
		)
	end,

	run = function(parser: cli.Parser, options: Context)
		local name = assert(parser:get("name"), "missing <name>")
		local repo = assert(parser:get("repo"), "missing --repo <owner/name>")

		local doc = runTransaction(options.dir, function(current)
			changeCheckSnooze(current, { repo = repo, name = name, snoozed = false, at = options.now() })
		end)

		writeResult(
			options,
			json.object({ revision = doc.revision, repo = repo, name = name }),
			`Unsnoozed {name} in {repo}`
		)
	end,
}

return table.freeze(command)
