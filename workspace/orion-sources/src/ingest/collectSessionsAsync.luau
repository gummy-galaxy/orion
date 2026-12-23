local json = require("@std/json")

local OrionCanvas = require("@workspace/orion-canvas/src")
local OrionCommon = require("@workspace/orion-common/src")
local adapterTypes = require("@root/types")
local findBranch = require("@root/findBranch")
local getUnix = require("@root/getUnix")
local ingestTypes = require("@root/ingest/types")

local findRef = OrionCanvas.findRef

type AgentVerbs = adapterTypes.AgentVerbs
type Record = adapterTypes.Record
type Context = adapterTypes.Context
type Session = adapterTypes.Session
type SessionCache = ingestTypes.SessionCache
type Doc = OrionCommon.Doc
type Item = OrionCommon.Item
type Source = OrionCommon.Source
type CommandRunner = OrionCommon.CommandRunner

local LOOKBACK_DAYS = 21

-- owner/name from a GitHub remote, over SSH or HTTPS.
local function parseRemote(remote: string): string?
	local repo = remote:match("[:/]([^/:]+/[^/]+)$")
	return if repo then (repo:gsub("%.git$", "")) else nil
end

-- The one card with this branch in any repository, for a session whose folder
-- has no remote, or is gone.
local function findOnlyBranch(doc: Doc, branch: string): Item?
	local found: Item? = nil

	for _, item in doc.nodes do
		local branchRef = findRef(item, "branch")
		local pull = findRef(item, "pull")
		local details = if pull then pull.details else nil

		if
			item.type == "task"
			and ((branchRef and branchRef.key:match("@(.+)$") == branch) or (details and details.branch == branch))
		then
			if found then
				return nil
			end

			found = item
		end
	end

	return found
end

local function getStateLabel(session: Session, agent: AgentVerbs): string
	return if session.state == "working" then `Working in {agent.name}` else `Waiting on you in {agent.name}`
end

--[[
	An agent's sessions as `session` refs on the cards whose branch they ran
	on, read through its adapter's agent verbs. It never adds cards: a session
	with no card on its branch waits for triage. A session's repository comes
	from its adapter or, failing that, from its folder's `origin` remote. What
	a session said stays out of the ref, so the canvas's files never copy a
	transcript; `readTurnsAsync` reads it live. A `cache` kept between calls
	skips what was already read.
]]
local function collectSessionsAsync(
	source: Source,
	agent: AgentVerbs,
	run: CommandRunner,
	context: Context,
	cache: SessionCache?
): { Record }
	local remembered: SessionCache = cache or { repos = {}, agent = {} }
	local since = getUnix(context.now) - LOOKBACK_DAYS * 86400
	local sessions = agent.listSessionsAsync(source, run, since, remembered.agent)
	local repos = remembered.repos
	local records: { Record } = {}

	local function getRepoAsync(cwd: string): string?
		if repos[cwd] == nil then
			local result = run({ "git", "-C", cwd, "remote", "get-url", "origin" })
			repos[cwd] = if result.ok then parseRemote((result.stdout:gsub("%s+$", ""))) or false else false
		end

		return repos[cwd] or nil
	end

	for _, session in sessions do
		local branch = session.branch

		if not branch then
			continue
		end

		local repo = session.repo or getRepoAsync(session.cwd)
		local details = json.object({ cwd = session.cwd, branch = branch, isLive = session.isLive })

		for field, value in session.details or {} do
			details[field] = value
		end

		table.insert(records, {
			ref = {
				source = source.id,
				kind = "session",
				key = session.title or branch,
				id = `{source.kind}:{session.id}`,
				updatedAt = os.date("!%Y-%m-%dT%H:%M:%SZ", session.updatedAt) :: string,
				checkedAt = context.now,
				stateLabel = getStateLabel(session, agent),
				sessionState = session.state,
				details = details,
			},
			label = session.title or branch,
			isUpdateOnly = true,
			isUncounted = true,
			setLabelOnUpdate = false,
			setRepoOnUpdate = false,
			findFallback = function(current: Doc): Item?
				return if repo then findBranch(current, repo, branch) else findOnlyBranch(current, branch)
			end,
		})
	end

	return records
end

return collectSessionsAsync
