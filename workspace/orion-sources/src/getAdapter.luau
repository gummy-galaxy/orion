local adapterTypes = require("@root/types")
local claudeCreateSource = require("@root/claude/createSource")
local claudeGetWatchPaths = require("@root/claude/getWatchPaths")
local claudeListSessionsAsync = require("@root/claude/listSessionsAsync")
local claudeReadTurnsAsync = require("@root/claude/readTurnsAsync")
local githubCollectAsync = require("@root/github/collectAsync")
local githubCreateSource = require("@root/github/createSource")
local githubLookupRefsAsync = require("@root/github/lookupRefsAsync")
local githubRefreshAsync = require("@root/github/refreshAsync")
local githubRefreshChangedAsync = require("@root/github/refreshChangedAsync")
local hopCollectAsync = require("@root/hop/collectAsync")
local hopCreateSource = require("@root/hop/createSource")
local jiraCollectAsync = require("@root/jira/collectAsync")
local jiraCreateSource = require("@root/jira/createSource")
local jiraLookupRefsAsync = require("@root/jira/lookupRefsAsync")
local orionCanvas = require("@workspace/orion-canvas/src")

local githubRefFromUrl = orionCanvas.githubRefFromUrl
local jiraRefFromKey = orionCanvas.jiraRefFromKey
local jiraRefFromUrl = orionCanvas.jiraRefFromUrl

type Adapter = adapterTypes.Adapter

local adapters: { [string]: Adapter } = {
	claude = {
		kind = "claude",
		createSource = claudeCreateSource,
		agent = {
			name = "Claude Code",
			listSessionsAsync = claudeListSessionsAsync,
			readTurnsAsync = claudeReadTurnsAsync,
			watchPaths = claudeGetWatchPaths,
		},
	},
	github = {
		kind = "github",
		createSource = githubCreateSource,
		source = {
			collectAsync = githubCollectAsync,
			refreshAsync = githubRefreshAsync,
			refreshChangedAsync = githubRefreshChangedAsync,
			refFromUrl = githubRefFromUrl,
			lookupRefsAsync = githubLookupRefsAsync,
		},
	},
	jira = {
		kind = "jira",
		createSource = jiraCreateSource,
		source = {
			collectAsync = jiraCollectAsync,
			refFromUrl = jiraRefFromUrl,
			refFromKey = jiraRefFromKey,
			lookupRefsAsync = jiraLookupRefsAsync,
		},
	},
	hop = {
		kind = "hop",
		createSource = hopCreateSource,
		source = { collectAsync = hopCollectAsync, collectOrder = 1 },
	},
}

local function getAdapter(kind: string): Adapter
	return assert(adapters[kind], `unknown source kind {kind}`)
end

return getAdapter
