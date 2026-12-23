local fs = require("@std/fs")
local json = require("@std/json")
local path = require("@std/path")
local test = require("@std/test")

local OrionStorage = require("@workspace/orion-storage/src")
local OrionTesting = require("@workspace/orion-testing/src")

local getBackups = OrionStorage.getBackups
local getWorkspaceDir = OrionStorage.getWorkspaceDir
local runTransaction = OrionStorage.runTransaction

test.case("backups lists newest first with revision, time, and size", function(assert)
	local dir, run = OrionTesting.createHarness("backups")
	local folder = path.join(dir, "backups")
	fs.createDirectory(folder)
	fs.writeStringToFile(path.join(folder, "orion-r2-20261002T010000Z.json"), "old")
	fs.writeStringToFile(path.join(folder, "orion-r1-20261003T010000Z.json"), "newer")
	local values = json.asArray(json.deserialize(run({ "backup", "list", "--json" })) :: json.Value)
	local first = if values then json.asObject(values[1]) else nil
	assert.eq(values and #values, 2)
	assert.eq(first and first.revision, 1)
	assert.eq(first and first.time, "2026-10-03T01:00:00Z")
	assert.eq(first and first.size, 5)
	assert.strContains(run({ "backup", "list" }), "r1  2026-10-03T01:00:00Z  5 bytes")
end)

test.case("--canvas lists backups from the selected canvas", function(assert)
	local root, run, setWorkspace = OrionTesting.createHarness("workspace-backups")
	run({ "canvas", "create", "roblox" })
	local roblox = getWorkspaceDir(root, "roblox")
	runTransaction(root, function() end)
	runTransaction(roblox, function() end)
	runTransaction(roblox, function() end)
	assert.eq(#getBackups(root), 1)
	assert.eq(#getBackups(roblox), 2)
	local defaultBackups = json.asArray(json.deserialize(run({ "backup", "list", "--json" })) :: json.Value)
	local selectedBackups =
		json.asArray(json.deserialize(run({ "backup", "list", "--json", "--canvas", "roblox" })) :: json.Value)
	assert.eq(defaultBackups and #defaultBackups, 1)
	assert.eq(selectedBackups and #selectedBackups, 2)
	setWorkspace("roblox")
	local configuredBackups = json.asArray(json.deserialize(run({ "backup", "list", "--json" })) :: json.Value)
	assert.eq(configuredBackups and #configuredBackups, 2)
	local overriddenBackups =
		json.asArray(json.deserialize(run({ "--canvas", "default", "backup", "list", "--json" })) :: json.Value)
	assert.eq(overriddenBackups and #overriddenBackups, 1)
end)
