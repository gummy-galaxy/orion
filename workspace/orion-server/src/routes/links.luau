local json = require("@std/json")
local net = require("@lute/net/server")

local orionCanvas = require("@workspace/orion-canvas/src")
local orionCommon = require("@workspace/orion-common/src")
local orionSources = require("@workspace/orion-sources/src")
local orionStorage = require("@workspace/orion-storage/src")
local shared = require("@root/routes/shared")

local getErrorText = orionCommon.getErrorText
local getLabel = orionCanvas.getLabel
local getStringField = orionCommon.getStringField
local getWorkspaceDir = orionStorage.getWorkspaceDir
local loadDoc = orionStorage.loadDoc
local lookupCardAsync = orionSources.lookupCardAsync
local readSourceCommands = orionSources.readSourceCommands
local runCommand = orionCommon.command

type CommandRunner = orionCommon.CommandRunner
type Response = shared.Response

local links = {}

-- Looks up the card a pasted link would make, without saving it, so the app can
-- place the card where it was asked for.
function links.handleAsync(request: net.ReceivedRequest, root: string, runner: CommandRunner?): Response
	if request.method ~= "POST" then
		return shared.reply(405, json.object({ error = "method not allowed" }))
	end

	local workspace = request.query.canvas
	if not workspace or not shared.isKnownWorkspace(root, workspace) then
		return shared.reply(404, json.object({ error = `unknown canvas: {workspace or ""}` }))
	end

	local parsed, body = pcall(shared.parseBody, request)
	local url = if parsed then getStringField(body.url) else nil
	if not url or not url:match("^https?://%S+$") then
		return shared.reply(400, json.object({ error = "expected a URL" }))
	end

	local doc = loadDoc(getWorkspaceDir(root, workspace))
	local now = os.date("!%Y-%m-%dT%H:%M:%SZ") :: string
	local succeeded, result =
		pcall(lookupCardAsync, url, doc, readSourceCommands(root, workspace), now, runner or runCommand)
	if not succeeded then
		return shared.reply(422, json.object({ error = getErrorText(result) }))
	end

	local item = result.item
	if result.status == "existing" then
		return shared.reply(200, json.object({ status = "existing", id = item.id, label = getLabel(item) }))
	end

	return shared.reply(200, json.object({ status = "found", id = item.id, data = item.data }))
end

return table.freeze(links)
