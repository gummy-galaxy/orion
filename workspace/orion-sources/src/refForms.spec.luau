local test = require("@std/test")

local adapterTypes = require("@root/types")
local getAdapter = require("@root/getAdapter")
local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")

local refForms = orionCanvas.refForms
local resolveRef = orionCanvas.resolveRef

type Source = orionCommon.Source
type SourceVerbs = adapterTypes.SourceVerbs

local SOURCES: { Source } = {
	{ id = "gh-enterprise", kind = "github", host = "github.example.com" },
	{ id = "jira", kind = "jira", browse = "https://jira.example.com/browse" },
}

test.case("every documented ref form resolves its example to its key", function(assert)
	for _, form in refForms do
		assert.eq(resolveRef(form.example, SOURCES).ref.key, form.key)
	end
end)

test.case("each form's adapter has the parser the form needs", function(assert)
	for _, form in refForms do
		local kind = form.kind

		if kind then
			local verbs = getAdapter(kind).source :: SourceVerbs
			local isUrl = form.example:match("^https?://") ~= nil
			assert.eq(if isUrl then verbs.refFromUrl ~= nil else verbs.refFromKey ~= nil, true)
		end
	end
end)
