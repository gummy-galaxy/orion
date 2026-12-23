local json = require("@std/json")

local adapterTypes = require("@root/types")
local findBranch = require("@root/findBranch")
local getGithubId = require("@root/github/refs/getGithubId")
local getInvolvedAsync = require("@root/github/api/getInvolvedAsync")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")
local setDesired = require("@root/github/pulls/setDesired")
local setPullRef = require("@root/github/pulls/setPullRef")

local findRef = orionCanvas.findRef
local getGithubKey = orionCanvas.getGithubKey

type Record = adapterTypes.Record
type Context = adapterTypes.Context
type Doc = orionCommon.Doc
type Item = orionCommon.Item
type Ref = orionCommon.Ref
type Source = orionCommon.Source
type CommandRunner = orionCommon.CommandRunner

local function collectAsync(source: Source, run: CommandRunner, context: Context): { Record }
	local pulls, issues, viewer =
		getInvolvedAsync(run, assert(source.host), assert(source.owners), context.since, source.include, source.exclude)
	local records: { Record } = {}

	for _, pull in pulls do
		local repo = `{pull.owner}/{pull.name}`
		local key = getGithubKey(pull.owner, pull.name, `#{pull.number}`, pull.host)
		local existing: Ref? = nil

		for _, item in context.doc.nodes do
			if item.type == "task" and findRef(item, "pull", key) then
				existing = findRef(item, "pull", key)
				break
			end
		end

		local temporary: Item = {
			id = "",
			type = "task",
			position = { x = 0, y = 0 },
			data = json.object({ refs = if existing then { existing } else {} }),
		}
		setPullRef(temporary, pull, source.id, viewer, context.now)
		local ref = assert(findRef(temporary, "pull", key))
		table.insert(records, {
			ref = ref,
			label = pull.title,
			repo = repo,
			itemKind = "pr",
			createStatus = "todo",
			findFallback = function(doc: Doc)
				local item = if pull.branch then findBranch(doc, repo, pull.branch) else nil
				return if item and not findRef(item, "pull") then item else nil
			end,
			updateStatus = function(item: Item)
				setDesired(item, pull, viewer)
			end,
			mentionText = `{pull.title} {pull.branch or ""} {pull.body or ""}`,
		})
	end

	for _, issue in issues do
		table.insert(records, {
			ref = {
				source = source.id,
				kind = "issue",
				key = getGithubKey(issue.owner, issue.name, `#{issue.number}`, issue.host),
				id = if issue.repoId then getGithubId(issue.repoId, `#{issue.number}`, issue.host) else nil,
				url = issue.url,
			},
			label = issue.title,
			repo = `{issue.owner}/{issue.name}`,
			itemKind = "placeholder",
			createStatus = "todo",
			createWho = "you",
		})
	end

	return records
end

return collectAsync
