local cli = require("@batteries/cli")
local json = require("@std/json")

local addArgument = require("@root/arguments/addArgument")
local context = require("@root/context")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")
local orionStorage = require("@workspace/orion-storage/src")

local checkLayout = orionCanvas.checkLayout
local loadDoc = orionStorage.loadDoc
local pad = orionCommon.pad
local resolveId = orionCanvas.resolveId

type Command = context.Command
type Context = context.Context
type Issue = orionCanvas.LayoutIssue

local function describe(issue: Issue): string
	local ids = table.concat(issue.ids, ", ")
	local bounds = issue.bounds

	if bounds == nil then
		return `{pad(issue.kind, 20)}{ids}`
	end

	return `{pad(issue.kind, 20)}{ids}  at {bounds.x}, {bounds.y} · {bounds.width} × {bounds.height}`
end

local function serialize(issue: Issue): json.Object
	local ids: json.Array = {}

	for _, id in issue.ids do
		table.insert(ids, id)
	end

	local bounds = issue.bounds
	local value = if bounds
		then json.object({ x = bounds.x, y = bounds.y, width = bounds.width, height = bounds.height })
		else json.null

	return json.object({ kind = issue.kind, ids = ids, bounds = value })
end

local command: Command = {
	help = "Report layout problems: overlaps, items outside their group, dangling links, and groups waiting for layout",
	mcp = {
		description = "Report layout problems from stored positions and sizes: "
			.. "overlapping siblings, children outside their group, links to missing items, and groups waiting "
			.. "for layout. Returns a list of {kind, ids, bounds} in canvas coordinates, with bounds null for a "
			.. "dangling link, and an empty list when the layout is clean.",
		annotations = { readOnlyHint = true },
	},
	define = function(parser: cli.Parser)
		addArgument(parser, "group", "option", { help = "Only problems in this group or inside it", type = "id" })
		parser:add("json", "flag", { help = "Print JSON" })
	end,

	run = function(parser: cli.Parser, options: Context)
		local doc = loadDoc(options.dir)
		local group = parser:get("group")
		local issues = checkLayout(doc, if group then resolveId(doc, group) else nil)

		if options.asJson then
			local values: json.Array = {}

			for _, issue in issues do
				table.insert(values, serialize(issue))
			end

			options.write(json.serialize(values, true))
		elseif #issues == 0 then
			options.write("No layout problems found.")
		else
			local lines: { string } = {}

			for _, issue in issues do
				table.insert(lines, describe(issue))
			end

			options.write(table.concat(lines, "\n"))
		end

		if #issues > 0 then
			options.exit(1)
		end
	end,
}

return table.freeze(command)
